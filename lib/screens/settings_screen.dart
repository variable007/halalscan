import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/history_store.dart';
import '../services/hybrid_ai_service.dart';
import '../services/l10n.dart';
import '../services/user_profile.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';
import '../main.dart' show kStaticAppCheckToken;

/// Settings — grouped sections: General, AI paths, Data, About.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameCtrl;

  /// Live Gemini Nano model status from the native hybrid AI bridge.
  final ValueNotifier<String> _nanoStatus = ValueNotifier('CHECKING');

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: UserProfile.instance.name);
    _refreshNanoStatus();
  }

  Future<void> _refreshNanoStatus() async {
    final status = await HybridAiService.instance.modelStatus();
    _nanoStatus.value = status;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nanoStatus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: UserProfile.instance,
      builder: (context, _) => Scaffold(
        backgroundColor: Tok.bg,
        appBar: AppBar(
          backgroundColor: Tok.bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new,
                size: 18, color: Tok.ink),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(
            t('settings.title'),
            style: tx(size: 16, weight: FontWeight.w800, color: Tok.ink),
          ),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              const SizedBox(height: 4),

              // ── General ──────────────────────────────────────────
              sectionLbl('General'),
              const SizedBox(height: 8),
              card(
                padding: const EdgeInsets.all(4),
                child: Column(
                  children: [
                    _tile(
                      icon: Icons.person_outline_rounded,
                      title: t('settings.nameSection'),
                      sub: UserProfile.instance.hasName
                          ? UserProfile.instance.name
                          : t('settings.nameHint'),
                      onTap: _editName,
                    ),
                    const Divider(height: 1, indent: 52),
                    _tile(
                      icon: Icons.public_rounded,
                      title: 'Country',
                      sub: UserProfile.instance.country,
                      onTap: _pickCountry,
                    ),
                    const Divider(height: 1, indent: 52),
                    _tile(
                      icon: Icons.language_rounded,
                      title: 'Language',
                      sub: 'English',
                      trailing: chip(
                          text: 'DEFAULT',
                          bg: Tok.emSoft,
                          fg: Tok.emSolid,
                          fontSize: 8.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── AI paths ─────────────────────────────────────────
              sectionLbl(t('settings.aiSection')),
              const SizedBox(height: 8),
              card(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _pathRow(
                      Icons.bolt_rounded,
                      t('settings.onDevice'),
                      t('settings.onDeviceBadge'),
                      t('settings.onDeviceSub'),
                      badgeBg: Tok.safeSoft,
                      badgeFg: Tok.safe,
                    ),
                    const SizedBox(height: 10),
                    // Gemini Nano status — live from the native hybrid bridge.
                    ValueListenableBuilder<String>(
                      valueListenable: _nanoStatus,
                      builder: (context2, status, child2) => _pathRow(
                        Icons.memory_rounded,
                        'Gemini Nano (on-device model)',
                        status,
                        'On-device triage reasoning; auto-downloads when '
                            'DOWNLOADABLE; falls back to cloud otherwise',
                        badgeBg: status == 'AVAILABLE'
                            ? Tok.safeSoft
                            : Tok.warnSoft,
                        badgeFg:
                            status == 'AVAILABLE' ? Tok.safe : Tok.warn,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _pathRow(
                      Icons.cloud_done_outlined,
                      t('settings.deepCheck'),
                      t('settings.deepCheckBadge'),
                      t('settings.deepCheckSub'),
                      badgeBg: Tok.emSoft,
                      badgeFg: Tok.emSolid,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Data ─────────────────────────────────────────────
              sectionLbl('Data'),
              const SizedBox(height: 8),
              card(
                padding: const EdgeInsets.all(4),
                child: _tile(
                  icon: Icons.delete_outline_rounded,
                  title: 'Clear scan history',
                  sub: 'Removes all saved scans from this device',
                  danger: true,
                  onTap: _confirmClearHistory,
                ),
              ),
              const SizedBox(height: 16),

              // ── Privacy ──────────────────────────────────────────
              sectionLbl(t('settings.privacySection')),
              const SizedBox(height: 8),
              card(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lock_outline_rounded,
                        size: 16, color: Tok.inkMute),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t('settings.privacy'),
                        style:
                            tx(size: 11.5, color: Tok.mut, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── About ────────────────────────────────────────────
              sectionLbl(t('settings.aboutSection')),
              const SizedBox(height: 8),
              card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset('assets/images/logo_mark.png',
                                width: 26, height: 26, fit: BoxFit.cover),
                          ),
                          const SizedBox(width: 8),
                          Text('HalalScan v1.2.1',
                            style: tx(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: Tok.ink)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t('settings.about'),
                      style: tx(size: 11, color: Tok.mut, height: 1.45),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Tok.bg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Tok.line),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('App Check debug token',
                                style: tx(
                                    size: 10,
                                    weight: FontWeight.w800,
                                    color: Tok.mut)),
                            const SizedBox(height: 4),
                            Text(kStaticAppCheckToken,
                                style: tx(size: 10, color: Tok.inkSoft),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 6),
                            GestureDetector(
                              onTap: () async {
                                await Clipboard.setData(ClipboardData(
                                    text: kStaticAppCheckToken));
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Debug token copied to clipboard')),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Tok.em,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text('Copy token',
                                    style: tx(
                                        size: 10.5,
                                        weight: FontWeight.w800,
                                        color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- tiles & rows ----

  Widget _tile({
    required IconData icon,
    required String title,
    String? sub,
    Widget? trailing,
    bool danger = false,
    VoidCallback? onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: danger ? Tok.dangerSoft : Tok.emSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon,
                    size: 17,
                    color: danger ? Tok.danger : Tok.emSolid),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: tx(
                            size: 12.5,
                            weight: FontWeight.w700,
                            color:
                                danger ? Tok.danger : Tok.ink)),
                    if (sub != null && sub.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tx(size: 10.5, color: Tok.mut)),
                    ],
                  ],
                ),
              ),
              ?trailing,
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded,
                  size: 18, color: Tok.inkMute),
            ],
          ),
        ),
      );

  Widget _pathRow(
    IconData icon,
    String label,
    String badge,
    String sub, {
    required Color badgeBg,
    required Color badgeFg,
  }) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Tok.emSolid),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: tx(
                        size: 12.5,
                        weight: FontWeight.w700,
                        color: Tok.ink)),
                const SizedBox(height: 2),
                Text(sub,
                    style: tx(size: 10.5, color: Tok.mut, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          chip(
              text: badge, bg: badgeBg, fg: badgeFg, fontSize: 8.5),
        ],
      );

  // ---- actions ----

  Future<void> _editName() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Tok.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, 16 + MediaQuery.of(sheetCtx).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Display name',
                style: tx(size: 14, weight: FontWeight.w800, color: Tok.ink)),
            const SizedBox(height: 10),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              style: tx(size: 13, color: Tok.ink),
              decoration: InputDecoration(
                hintText: t('settings.nameHint'),
                hintStyle: tx(size: 12.5, color: Tok.inkMute),
                isDense: true,
                filled: true,
                fillColor: Tok.field,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            primaryBtn('Save', () {
              UserProfile.instance.setName(_nameCtrl.text);
              Navigator.of(sheetCtx).pop();
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCountry() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Tok.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text('Select your country',
                  style:
                      tx(size: 14, weight: FontWeight.w800, color: Tok.ink)),
            ),
            for (final c in UserProfile.countries)
              ListTile(
                dense: true,
                title: Text(c,
                    style: tx(
                        size: 13,
                        weight: c == UserProfile.instance.country
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: c == UserProfile.instance.country
                            ? Tok.emSolid
                            : Tok.ink)),
                trailing: c == UserProfile.instance.country
                    ? const Icon(Icons.check_circle_rounded,
                        size: 18, color: Tok.emSolid)
                    : null,
                onTap: () {
                  UserProfile.instance.setCountry(c);
                  Navigator.of(sheetCtx).pop();
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClearHistory() {
    // Confirmation dialog before an irreversible data wipe.
    return showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Tok.card,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Clear scan history?',
            style: tx(size: 15, weight: FontWeight.w800, color: Tok.ink)),
        content: Text(
          'All saved scans on this device will be permanently deleted. '
          'This cannot be undone.',
          style: tx(size: 12.5, color: Tok.mut, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text('Cancel',
                style: tx(size: 13, weight: FontWeight.w700, color: Tok.mut)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogCtx).pop();
              await HistoryStore.instance.clear();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(t('history.deleted')),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Tok.ink,
                  ),
                );
              }
            },
            child: Text('Delete',
                style:
                    tx(size: 13, weight: FontWeight.w800, color: Tok.danger)),
          ),
        ],
      ),
    );
  }
}
