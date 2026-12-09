import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

/// Identifiers stored in `accounts.provider`.
class QuotaProviderId {
  static const String opencode = 'opencode';
  static const String openkodo = 'openkodo';
  static const String commandcode = 'commandcode';
  static const String opendesign = 'opendesign';
}

/// Static description of a provider, used by the login and accounts UI.
class ProviderInfo {
  const ProviderInfo({
    required this.id,
    required this.displayName,
    required this.credentialLabel,
    required this.credentialHint,
    required this.website,
    required this.planSummary,
    this.supportsLiveUsage = true,
    this.keyPrefix,
  });

  final String id;
  final String displayName;

  /// What the user pastes: an API key for every provider except OpenCode,
  /// which keeps the console session cookie flow.
  final String credentialLabel;
  final String credentialHint;
  final String website;

  /// One-line plan/allowance summary shown before the user adds the account.
  final String planSummary;
  final bool supportsLiveUsage;
  final String? keyPrefix;

  bool get isOpencode => id == QuotaProviderId.opencode;
}

class ProviderInfoCatalog {
  static const ProviderInfo opencode = ProviderInfo(
    id: QuotaProviderId.opencode,
    displayName: 'OpenCode Go',
    credentialLabel: '控制台 Cookie',
    credentialHint: '登录 opencode.ai 后粘贴 __Host-console_session',
    website: 'https://opencode.ai',
    planSummary: 'Go \$10 / Go Plus \$40 / Go Teams \$20·人；5 小时 20%、每周 50%',
  );

  static const ProviderInfo openkodo = ProviderInfo(
    id: QuotaProviderId.openkodo,
    displayName: 'OpenKodo',
    credentialLabel: 'API Key',
    credentialHint: '以 ok_live_ 开头的 API Key（Console → API keys）',
    website: 'https://openkodo.dev',
    planSummary: 'Lite \$4.99/\$40 · Go \$9.9/\$100 · Pro \$19.9/\$250 · Max \$99/\$1,250',
    keyPrefix: 'ok_live_',
  );

  static const ProviderInfo commandcode = ProviderInfo(
    id: QuotaProviderId.commandcode,
    displayName: 'Command Code',
    credentialLabel: 'API Key',
    credentialHint: 'Command Code API Key（Studio → API keys，CLI 与 API 共用）',
    website: 'https://commandcode.ai',
    planSummary: 'Go \$1 · GOAT \$10 · Pro \$20 · Max 10× \$100 · Max 20× \$200',
  );

  static const ProviderInfo opendesign = ProviderInfo(
    id: QuotaProviderId.opendesign,
    displayName: 'OpenDesign Go',
    credentialLabel: 'API Key',
    credentialHint: '暂未开放额度查询接口，仅支持在 Cloud 控制台查看',
    website: 'https://go.open-design.ai',
    planSummary:
        'Go \$10/池 \$60 · Plus \$20/\$80 · Pro \$100/\$180 · Max \$200/\$300',
    supportsLiveUsage: false,
  );

  static const List<ProviderInfo> all = [
    opencode,
    openkodo,
    commandcode,
    opendesign,
  ];

  static ProviderInfo byId(String id) {
    for (final info in all) {
      if (info.id == id) return info;
    }
    return opencode;
  }
}

/// Result of one quota request, before SyncService wraps it in a QuotaResult.
class QuotaSnapshot {
  const QuotaSnapshot({
    required this.windows,
    this.plan,
    this.displayName,
    this.accountEmail,
  });

  final List<QuotaWindow> windows;
  final String? plan;
  final String? displayName;
  final String? accountEmail;
}

class QuotaProviderException implements Exception {
  const QuotaProviderException(this.message, {this.auth = false});

  final String message;
  final bool auth;

  @override
  String toString() => message;
}

/// Fetches the set of usage windows for one credential.
abstract class QuotaProvider {
  QuotaProvider({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  ProviderInfo get info;

  Future<QuotaSnapshot> fetch(String credential);

  void close() => _client.close();

  Future<Map<String, Object?>> _getJson(
    Uri uri,
    String credential, {
    Map<String, String>? extraHeaders,
  }) async {
    final response = await _client
        .get(
          uri,
          headers: {
            'Authorization': 'Bearer ${credential.trim()}',
            'Accept': 'application/json',
            ...?extraHeaders,
          },
        )
        .timeout(const Duration(seconds: 30));
    if (response.statusCode == 401 || response.statusCode == 403) {
      final hint = info.id == QuotaProviderId.commandcode
          ? '（需 Studio → API keys 创建的 Key）'
          : '';
      throw QuotaProviderException(
        '${info.displayName} 凭证已失效$hint，请重新填写',
        auth: true,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw QuotaProviderException(
        '${info.displayName} 接口返回 HTTP ${response.statusCode}',
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map) {
      throw QuotaProviderException('${info.displayName} 返回了无法解析的数据');
    }
    return decoded.cast<String, Object?>();
  }
}

double _num(Object? value) => (value as num?)?.toDouble() ?? 0;

DateTime? _iso(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value)?.toUtc();
}

int _resetInSec(DateTime? resetAt) {
  if (resetAt == null) return 0;
  final diff = resetAt.difference(DateTime.now().toUtc()).inSeconds;
  return diff > 0 ? diff : 0;
}

QuotaWindow _percentWindow(String label, double percent, DateTime? resetAt) {
  final used = percent.clamp(0, 100).toDouble();
  return QuotaWindow(
    label: label,
    used: used,
    remaining: 100 - used,
    total: 100,
    unit: '%',
    resetAt: resetAt,
    resetInSec: _resetInSec(resetAt),
  );
}

class OpenKodoQuotaProvider extends QuotaProvider {
  OpenKodoQuotaProvider({super.client});

  static const String usageUrl = 'https://api.openkodo.dev/api/plugin/usage';
  static const _fiveHours = Duration(hours: 5);
  static const _sevenDays = Duration(days: 7);

  @override
  ProviderInfo get info => ProviderInfoCatalog.openkodo;

  @override
  Future<QuotaSnapshot> fetch(String credential) async {
    final body = await _getJson(Uri.parse(usageUrl), credential);
    final data = body['data'] is Map
        ? (body['data'] as Map).cast<String, Object?>()
        : body;

    final included = _num(data['credits_included_micros']);
    final remaining = _num(data['credits_remaining_micros']);
    final per5h = _num(data['credits_per_5h_micros']);
    final per7d = _num(data['credits_per_week_micros']);
    final cost5h = _num(data['cost_5h_micros']);
    final cost7d = _num(data['cost_7d_micros']);

    double pct(Object? explicit, double used, double limit) {
      if (explicit is num) return explicit.toDouble();
      return limit > 0 ? (used / limit) * 100 : 0;
    }

    final reset5h =
        _iso(data['resets_5h_at']) ??
        _iso(data['oldest_5h'])?.add(_fiveHours);
    final reset7d =
        _iso(data['resets_7d_at']) ??
        _iso(data['oldest_7d'])?.add(_sevenDays);

    final windows = <QuotaWindow>[];
    if (per5h > 0) {
      windows.add(
        _percentWindow(
          '5 小时',
          pct(data['window_5h_used_pct'], cost5h, per5h),
          reset5h,
        ),
      );
    }
    if (per7d > 0) {
      windows.add(
        _percentWindow(
          '7 天',
          pct(data['window_7d_used_pct'], cost7d, per7d),
          reset7d,
        ),
      );
    }
    if (included > 0) {
      windows.add(
        _percentWindow(
          '本月',
          pct(data['plan_used_pct'], included - remaining, included),
          _iso(data['period_end']),
        ),
      );
    }

    return QuotaSnapshot(
      windows: windows,
      plan: data['plan']?.toString(),
      displayName: data['name']?.toString(),
      accountEmail: data['email']?.toString(),
    );
  }
}

class CommandCodeQuotaProvider extends QuotaProvider {
  CommandCodeQuotaProvider({super.client});

  static const String _base = 'https://api.commandcode.ai';

  @override
  ProviderInfo get info => ProviderInfoCatalog.commandcode;

  @override
  Future<QuotaSnapshot> fetch(String credential) async {
    final whoami = await _getJson(Uri.parse('$_base/v1/whoami?limits=1'), credential);
    final org = whoami['org'] is Map
        ? (whoami['org'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final orgId = org['id']?.toString();

    final query = orgId == null || orgId.isEmpty ? '' : '?orgId=$orgId';
    final creditsBody = await _getJson(
      Uri.parse('$_base/v1/billing/credits$query'),
      credential,
    );
    final subscriptionBody = await _getJson(
      Uri.parse('$_base/v1/billing/subscriptions$query'),
      credential,
    );
    final bundle = subscriptionBody['data'] is Map
        ? (subscriptionBody['data'] as Map).cast<String, Object?>()
        : const <String, Object?>{};

    final periodStart = _iso(bundle['currentPeriodStart']);
    final periodEnd = _iso(bundle['currentPeriodEnd']);
    final summaryBody = await _getJson(
      Uri.parse(
        '$_base/v1/usage/summary'
        '${_withParams(orgId, since: periodStart?.toIso8601String())}',
      ),
      credential,
    );

    final credits = creditsBody['credits'] is Map
        ? (creditsBody['credits'] as Map).cast<String, Object?>()
        : creditsBody;
    final monthly = _num(credits['monthlyCredits']);
    final purchased = _num(credits['purchasedCredits']);
    final free = _num(credits['freeCredits']);
    final total = monthly + purchased + free;
    final used = _num(summaryBody['totalCost']).clamp(0, total).toDouble();

    final windows = <QuotaWindow>[
      if (total > 0)
        QuotaWindow(
          label: '本月额度',
          used: used,
          remaining: (total - used).clamp(0, total).toDouble(),
          total: total,
          unit: '\$',
          resetAt: periodEnd,
          resetInSec: _resetInSec(periodEnd),
        ),
    ];

    // The CLI reads both rolling windows from whoami's `limits` payload.
    // Accept either a nested map or a flat pair of numbers so a backend
    // reshape degrades to "no extra windows" instead of failing the request.
    final limits = _firstMap([whoami['limits'], whoami['rateLimits'], org['limits']]);
    final fiveHour = _rollingWindow(limits, const ['fiveHour', 'five_hour', '5h'], 5);
    final weekly = _rollingWindow(limits, const ['weekly', 'week'], 7);
    if (fiveHour != null) windows.insert(0, fiveHour);
    if (weekly != null) windows.add(weekly);

    return QuotaSnapshot(
      windows: windows,
      plan: bundle['planId']?.toString() ?? credits['planId']?.toString(),
      displayName: org['login']?.toString(),
    );
  }

  static String _withParams(String? orgId, {String? since}) {
    final params = <String, String>{
      if (orgId != null && orgId.isNotEmpty) 'orgId': orgId,
      'since': ?since,
    };
    if (params.isEmpty) return '';
    return '?${params.entries.map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}').join('&')}';
  }

  static Map<String, Object?> _firstMap(List<Object?> candidates) {
    for (final candidate in candidates) {
      if (candidate is Map) return candidate.cast<String, Object?>();
    }
    return const {};
  }

  static QuotaWindow? _rollingWindow(
    Map<String, Object?> limits,
    List<String> keys,
    int hours,
  ) {
    for (final key in keys) {
      final raw = limits[key];
      if (raw is! Map) continue;
      final map = raw.cast<String, Object?>();
      final used = _num(map['used']);
      final cap = _num(map['cap'] ?? map['limit']);
      if (cap <= 0) continue;
      final resetAt = _iso(map['resetAt']) ?? _iso(map['resetsAt']);
      final fallbackReset = resetAt ?? DateTime.now().toUtc().add(Duration(hours: hours));
      return _percentWindow(
        hours == 5 ? '5 小时' : '每周',
        (used / cap) * 100,
        fallbackReset,
      );
    }
    return null;
  }
}

/// OpenDesign Cloud has no public usage endpoint yet; the account can still be
/// added so its plan is visible, but syncing reports this explicitly instead
/// of pretending the numbers are live.
class OpenDesignQuotaProvider extends QuotaProvider {
  OpenDesignQuotaProvider({super.client});

  @override
  ProviderInfo get info => ProviderInfoCatalog.opendesign;

  @override
  Future<QuotaSnapshot> fetch(String credential) async {
    throw const QuotaProviderException(
      'OpenDesign Go 暂未公开额度查询接口，请在 go.open-design.ai 控制台查看',
    );
  }
}

/// Builds the provider map used by SyncService and the login UI.
Map<String, QuotaProvider> buildQuotaProviders({http.Client? client}) {
  return {
    QuotaProviderId.openkodo: OpenKodoQuotaProvider(client: client),
    QuotaProviderId.commandcode: CommandCodeQuotaProvider(client: client),
    QuotaProviderId.opendesign: OpenDesignQuotaProvider(client: client),
  };
}
