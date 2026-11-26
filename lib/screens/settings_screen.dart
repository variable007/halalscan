import 'package:flutter/material.dart';

import '../services/l10n.dart';
import '../services/user_profile.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';

/// Layar Pengaturan: bahasa (ID/EN), nama sapaan, status jalur AI, privasi.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: UserProfile.instance.name);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([L10n.instance, UserProfile.instance]),
      builder: (context, _) {
        final lang = L10n.instance.lang;
        return Scaffold(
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

                // ---- bahasa ----
                sectionLbl(t('settings.langSection')),
                const SizedBox(height: 8),
                card(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (final l in AppLang.values) ...[
                            Expanded(
                              child: _langOption(
                                lang: l,
                                active: lang == l,
                              ),
                            ),
                            if (l != AppLang.values.last)
                              const SizedBox(width: 8),
                          ],
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        t('settings.langDesc'),
                        style: tx(size: 10.5, color: Tok.mut, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ---- nama sapaan ----
                sectionLbl(t('settings.nameSection')),
                const SizedBox(height: 8),
                card(
                  padding: const EdgeInsets.all(12),
                  child: _nameField(),
                ),
                const SizedBox(height: 16),

                // ---- status jalur AI ----
                sectionLbl(t('settings.aiSection')),
                const SizedBox(height: 8),
                card(
                  child: Column(
                    children: [
                      _pathRow(
                        t('settings.onDevice'),
                        t('settings.onDeviceBadge'),
                        t('settings.onDeviceSub'),
                      ),
                      const SizedBox(height: 10),
                      _pathRow(
                        t('settings.deepCheck'),
                        t('settings.deepCheckBadge'),
                        t('settings.deepCheckSub'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ---- privasi ----
                sectionLbl(t('settings.privacySection')),
                const SizedBox(height: 8),
                card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('settings.privacy'),
                        style: tx(size: 11.5, color: Tok.mut, height: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ---- tentang ----
                sectionLbl(t('settings.aboutSection')),
                const SizedBox(height: 8),
                card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('HalalScan v1.0.2',
                          style: tx(
                              size: 12.5,
                              weight: FontWeight.w700,
                              color: Tok.ink)),
                      const SizedBox(height: 4),
                      Text(
                        t('settings.about'),
                        style: tx(size: 11, color: Tok.mut, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _langOption({required AppLang lang, required bool active}) =>
      GestureDetector(
        onTap: () async {
          await L10n.instance.setLang(lang);
          T.instance.refresh();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
          decoration: BoxDecoration(
            color: active ? Tok.emSoft : Tok.field,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? Tok.emSolid : Tok.line,
              width: active ? 1.6 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(lang.flag, style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  lang.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tx(
                    size: 11.5,
                    weight: active ? FontWeight.w800 : FontWeight.w600,
                    color: active ? Tok.emSolid : Tok.mut,
                  ),
                ),
              ),
              if (active) ...[
                const SizedBox(width: 4),
                const Icon(Icons.check_circle_rounded,
                    size: 14, color: Tok.emSolid),
              ],
            ],
          ),
        ),
      );

  Widget _nameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _nameCtrl,
          textCapitalization: TextCapitalization.words,
          style: tx(size: 13, color: Tok.ink),
          decoration: InputDecoration(
            hintText: t('settings.nameHint'),
            hintStyle: tx(size: 12.5, color: Tok.inkMute),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 10),
            filled: true,
            fillColor: Tok.field,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (v) => UserProfile.instance.setName(v),
        ),
        const SizedBox(height: 6),
        Text(t('settings.nameDesc'),
            style: tx(size: 10.5, color: Tok.mut, height: 1.4)),
      ],
    );
  }

  Widget _pathRow(String label, String badge, String sub) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
            text: badge,
            bg: Tok.pathBg,
            fg: Tok.mut,
            fontSize: 9,
          ),
        ],
      );
}
