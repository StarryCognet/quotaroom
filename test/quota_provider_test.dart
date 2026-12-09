import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quotaroom/data/quota_provider.dart';

void main() {
  group('OpenKodoQuotaProvider', () {
    test('maps the plugin usage payload into three windows', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), OpenKodoQuotaProvider.usageUrl);
        expect(request.headers['Authorization'], 'Bearer ok_live_test');
        return http.Response(
          jsonEncode({
            'plan': 'Go',
            'credits_included_micros': 100000000,
            'credits_remaining_micros': 60000000,
            'credits_per_5h_micros': 25000000,
            'credits_per_week_micros': 50000000,
            'cost_5h_micros': 5000000,
            'cost_7d_micros': 10000000,
            'window_5h_used_pct': 20,
            'window_7d_used_pct': 20,
            'plan_used_pct': 40,
            'resets_5h_at': '2030-01-01T05:00:00.000Z',
            'resets_7d_at': '2030-01-07T00:00:00.000Z',
            'period_end': '2030-02-01T00:00:00.000Z',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final provider = OpenKodoQuotaProvider(client: client);
      final snapshot = await provider.fetch('ok_live_test');

      expect(snapshot.plan, 'Go');
      expect(snapshot.windows.map((w) => w.label), ['5 小时', '7 天', '本月']);
      expect(snapshot.windows[0].used, 20);
      expect(snapshot.windows[1].used, 20);
      expect(snapshot.windows[2].used, 40);
      expect(snapshot.windows[0].unit, '%');
      expect(snapshot.windows[2].remaining, 60);
    });

    test('falls back to cost/limit when percentage fields are absent', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'credits_included_micros': 100000000,
            'credits_remaining_micros': 50000000,
            'credits_per_5h_micros': 25000000,
            'cost_5h_micros': 12500000,
            'oldest_5h': '2030-01-01T00:00:00.000Z',
          }),
          200,
        );
      });

      final provider = OpenKodoQuotaProvider(client: client);
      final snapshot = await provider.fetch('ok_live_test');

      expect(snapshot.windows, hasLength(2));
      expect(snapshot.windows.first.used, 50);
      // Missing resets_5h_at: the block start plus five hours is used.
      expect(
        snapshot.windows.first.resetAt,
        DateTime.parse('2030-01-01T05:00:00.000Z'),
      );
    });

    test('401 becomes an auth failure', () async {
      final client = MockClient(
        (request) async => http.Response('{"error":"nope"}', 401),
      );
      final provider = OpenKodoQuotaProvider(client: client);

      expect(
        () => provider.fetch('ok_live_bad'),
        throwsA(
          isA<QuotaProviderException>().having((e) => e.auth, 'auth', isTrue),
        ),
      );
    });
  });

  group('CommandCodeQuotaProvider', () {
    test('combines whoami, credits, subscription and summary', () async {
      final client = MockClient((request) async {
        final path = request.url.path;
        switch (path) {
          case '/v1/whoami':
            expect(request.url.queryParameters['limits'], '1');
            return http.Response(
              jsonEncode({
                'org': {'id': 'org_1', 'login': 'me'},
                'limits': {
                  'fiveHour': {
                    'used': 5,
                    'cap': 20,
                    'resetAt': '2030-01-01T05:00:00.000Z',
                  },
                  'weekly': {
                    'used': 10,
                    'cap': 50,
                    'resetAt': '2030-01-07T00:00:00.000Z',
                  },
                },
              }),
              200,
            );
          case '/v1/billing/credits':
            expect(request.url.queryParameters['orgId'], 'org_1');
            return http.Response(
              jsonEncode({
                'credits': {
                  'monthlyCredits': 100,
                  'purchasedCredits': 0,
                  'freeCredits': 0,
                  'planId': 'goat',
                },
              }),
              200,
            );
          case '/v1/billing/subscriptions':
            return http.Response(
              jsonEncode({
                'data': {
                  'planId': 'goat',
                  'currentPeriodStart': '2030-01-01T00:00:00.000Z',
                  'currentPeriodEnd': '2030-02-01T00:00:00.000Z',
                },
              }),
              200,
            );
          case '/v1/usage/summary':
            return http.Response(jsonEncode({'totalCost': 25}), 200);
          default:
            fail('unexpected request $path');
        }
      });

      final provider = CommandCodeQuotaProvider(client: client);
      final snapshot = await provider.fetch('cmd_key');

      expect(snapshot.plan, 'goat');
      expect(snapshot.displayName, 'me');
      expect(snapshot.windows.map((w) => w.label), ['5 小时', '本月额度', '每周']);
      expect(snapshot.windows[0].used, 25);
      expect(snapshot.windows[1].used, 25);
      expect(snapshot.windows[1].total, 100);
      expect(snapshot.windows[1].unit, '\$');
      expect(snapshot.windows[2].used, 20);
    });

    test('reports a helpful message when the key is rejected', () async {
      final client = MockClient(
        (request) async =>
            http.Response('{"error":{"code":"UNAUTHORIZED"}}', 401),
      );
      final provider = CommandCodeQuotaProvider(client: client);

      expect(
        () => provider.fetch('bad'),
        throwsA(
          isA<QuotaProviderException>()
              .having((e) => e.auth, 'auth', isTrue)
              .having((e) => e.message, 'message', contains('Studio')),
        ),
      );
    });
  });

  test('OpenDesign explains that live usage is unavailable', () async {
    final provider = OpenDesignQuotaProvider(
      client: MockClient((request) async => http.Response('{}', 200)),
    );

    expect(
      () => provider.fetch('any'),
      throwsA(isA<QuotaProviderException>()),
    );
  });
}
