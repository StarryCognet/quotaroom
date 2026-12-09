import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../core/i18n.dart';
import '../../core/platform.dart';
import '../../data/quota_provider.dart';

/// One API-key provider chosen in the login sheet.
class ProviderCredential {
  const ProviderCredential({required this.provider, required this.key});

  final ProviderInfo provider;
  final String key;
}

/// Lets the user add an API-key based provider (OpenKodo / Command Code).
/// OpenDesign is listed with its plans but cannot be added yet because it has
/// no public usage endpoint.
Future<ProviderCredential?> showProviderLoginSheet(
  BuildContext context,
  L10n l10n,
) {
  return showFormSheet<ProviderCredential>(
    context: context,
    props: const SheetProps(detents: [0.75, 0.95]),
    builder: (_) => _ProviderLoginForm(l10n: l10n),
  );
}

class _ProviderLoginForm extends StatefulWidget {
  const _ProviderLoginForm({required this.l10n});

  final L10n l10n;

  @override
  State<_ProviderLoginForm> createState() => _ProviderLoginFormState();
}

class _ProviderLoginFormState extends State<_ProviderLoginForm> {
  static final List<ProviderInfo> _choices = ProviderInfoCatalog.all
      .where((info) => !info.isOpencode)
      .toList();

  late ProviderInfo _selected = _choices.first;
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_selected.supportsLiveUsage) {
      setState(() => _error = '该厂商暂不支持实时额度查询');
      return;
    }
    final key = _controller.text.trim();
    if (key.isEmpty) {
      setState(() => _error = '请粘贴 ${_selected.displayName} 的 API Key');
      return;
    }
    final prefix = _selected.keyPrefix;
    if (prefix != null && !key.startsWith(prefix)) {
      setState(() => _error = '${_selected.displayName} 的 Key 通常以 $prefix 开头');
      return;
    }
    Navigator.of(context).pop(
      ProviderCredential(provider: _selected, key: key),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '添加其他厂商',
              style: AppTextStyle.title2
                  .of(context, emphasized: true)
                  .copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 6),
            Text(
              '这几家用 API Key 直接读取额度窗口，不需要浏览器登录。',
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            for (final info in _choices) ...[
              _ProviderTile(
                info: info,
                selected: info.id == _selected.id,
                onTap: () => setState(() {
                  _selected = info;
                  _error = null;
                }),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 6),
            Text(
              '${_selected.displayName} ${_selected.credentialLabel}',
              style: AppTextStyle.footnote
                  .of(context, emphasized: true)
                  .copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _controller,
              enabled: _selected.supportsLiveUsage,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: _selected.credentialHint,
                errorText: _error,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '额度只读，不会创建密钥或产生费用。凭证仅保存在本机安全存储。',
              style: AppTextStyle.caption2
                  .of(context)
                  .copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(widget.l10n.t('cancel')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _selected.supportsLiveUsage ? _submit : null,
                    child: Text(widget.l10n.t('confirm')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderTile extends StatelessWidget {
  const _ProviderTile({
    required this.info,
    required this.selected,
    required this.onTap,
  });

  final ProviderInfo info;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final enabled = info.supportsLiveUsage;
    final border = selected ? scheme.primary : scheme.outlineVariant;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.45)
              : surfaceFor(scheme),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: selected ? 1.6 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    info.displayName,
                    style: AppTextStyle.headline
                        .of(context, emphasized: true)
                        .copyWith(
                          color: enabled
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                        ),
                  ),
                ),
                if (!enabled)
                  Text(
                    '暂不可用',
                    style: AppTextStyle.caption2
                        .of(context)
                        .copyWith(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              info.planSummary,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Color surfaceFor(ColorScheme scheme) =>
      isDesktop ? scheme.surfaceContainerLow : scheme.surfaceContainerHighest;
}
