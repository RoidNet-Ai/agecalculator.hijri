import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backup/backup.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/purchases/paywall.dart';
import '../../core/purchases/purchase_service.dart';
import '../../core/notifications/reminder_service.dart';
import '../../core/state/app_store.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _backup(BuildContext context, AppState app) async {
    final messenger = ScaffoldMessenger.of(context);
    final bad = context.tr('restoreBad');
    final box = context.findRenderObject() as RenderBox?;
    if (app.people.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(context.tr('peopleEmptyTitle'))),
      );
      return;
    }
    // Offer both outputs: a shared file, or the raw text on the clipboard.
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(ctx.tr('backupAction')),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'share'),
            child: Text(ctx.tr('backupShareAction')),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'copy'),
            child: Text(ctx.tr('backupCopyAction')),
          ),
        ],
      ),
    );
    if (choice == null) return;
    try {
      if (choice == 'copy') {
        await Clipboard.setData(ClipboardData(text: exportBackup(app)));
        if (!context.mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text(context.tr('backupCopied'))),
        );
        return;
      }
      final file = File(
        '${Directory.systemTemp.path}/birthdays-backup-${DateTime.now().toIso8601String().substring(0, 10)}.json',
      );
      await file.writeAsString(exportBackup(app));
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(bad)));
    }
  }

  Future<void> _restore(BuildContext context, AppController ctrl) async {
    final text = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    final ok = context.tr('restoreOk');
    final bad = context.tr('restoreBad');
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('restoreAction')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: text,
              maxLines: 6,
              decoration: InputDecoration(hintText: ctx.tr('restoreHint')),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                spacing: 4,
                children: [
                  TextButton(
                    onPressed: () async {
                      final data = await Clipboard.getData(
                        Clipboard.kTextPlain,
                      );
                      if (data?.text != null) text.text = data!.text!;
                    },
                    child: Text(ctx.tr('pasteAction')),
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await FilePicker.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['json', 'txt'],
                      );
                      if (picked.isNotEmpty) {
                        final bytes = await picked.single.readAsBytes();
                        text.text = utf8.decode(bytes, allowMalformed: true);
                      }
                    },
                    child: Text(ctx.tr('restorePickFile')),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.tr('ok')),
          ),
        ],
      ),
    );
    if (go != true) return;
    try {
      final people = parseBackup(text.text);
      if (people.isEmpty) throw const FormatException('empty backup');
      final n = ctrl.mergePeople(people);
      messenger.showSnackBar(
        SnackBar(content: Text(ok.replaceAll('{n}', '$n'))),
      );
    } on FormatException {
      messenger.showSnackBar(SnackBar(content: Text(bad)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final ctrl = ref.read(appProvider.notifier);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    Widget header(String text) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settingsTitle'))),
      body: SafeArea(
        child: ListView(
          children: [
            header(context.tr('sectionCalendar')),
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: Text(context.tr('hijriAdjustTitle')),
              subtitle: Text(context.tr('hijriAdjustSub')),
              trailing: Text(switch (app.hijriAdjust) {
                0 => context.tr('adjustNone'),
                > 0 => context.tr('adjustPlus', {'n': '${app.hijriAdjust}'}),
                _ => context.tr('adjustMinus', {'n': '${app.hijriAdjust.abs()}'}),
              }, style: theme.textTheme.labelLarge),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
              child: Slider(
                value: app.hijriAdjust.toDouble(),
                min: -2,
                max: 2,
                divisions: 4,
                label: '${app.hijriAdjust}',
                onChanged: (v) => ctrl.setHijriAdjust(v.round()),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
              child: Text(
                context.tr('calendarNote'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            header(context.tr('sectionGeneral')),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active_outlined),
              title: Text(context.tr('remindersTitle')),
              subtitle: Text(context.tr('remindersOn')),
              value: app.reminders,
              onChanged: (on) async {
                if (!on) {
                  ctrl.setReminders(false);
                  return;
                }
                final messenger = ScaffoldMessenger.of(context);
                final denied = context.tr('remindersDenied');
                final ok = await ReminderService.instance.requestPermission();
                if (ok) {
                  ctrl.setReminders(true);
                } else {
                  messenger.showSnackBar(SnackBar(content: Text(denied)));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.language_rounded),
              title: Text(context.tr('language')),
              subtitle: Text(
                Strings.nativeNames[app.localeCode] ?? context.tr('langSystem'),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => SafeArea(
                    child: RadioGroup<String>(
                      groupValue: app.localeCode,
                      onChanged: (v) {
                        ctrl.setLocale(v ?? 'system');
                        Navigator.pop(context);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<String>(
                            value: 'system',
                            title: Text(context.tr('langSystem')),
                          ),
                          for (final c in Strings.supportedCodes)
                            RadioListTile<String>(
                              value: c,
                              title: Text(Strings.nativeNames[c]!),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: Text(context.tr('theme')),
              subtitle: Text(switch (app.themeCode) {
                'light' => context.tr('themeLight'),
                'dark' => context.tr('themeDark'),
                _ => context.tr('themeSystem'),
              }),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => SafeArea(
                    child: RadioGroup<String>(
                      groupValue: app.themeCode,
                      onChanged: (v) {
                        ctrl.setTheme(v ?? 'system');
                        Navigator.pop(context);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<String>(
                            value: 'system',
                            title: Text(context.tr('themeSystem')),
                          ),
                          RadioListTile<String>(
                            value: 'light',
                            title: Text(context.tr('themeLight')),
                          ),
                          RadioListTile<String>(
                            value: 'dark',
                            title: Text(context.tr('themeDark')),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            header(context.tr('backupTitle')),
            ListTile(
              leading: const Icon(Icons.upload_file_rounded),
              title: Text(context.tr('backupAction')),
              subtitle: Text(context.tr('backupSub')),
              onTap: () => _backup(context, app),
            ),
            ListTile(
              leading: const Icon(Icons.download_rounded),
              title: Text(context.tr('restoreAction')),
              subtitle: Text(context.tr('restoreSub')),
              onTap: () => _restore(context, ctrl),
            ),
            header(context.tr('sectionSupport')),
            ValueListenableBuilder<bool>(
              valueListenable: PurchaseService.instance.isPro,
              builder: (context, pro, _) => pro
                  ? const SizedBox.shrink()
                  : Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.workspace_premium_outlined),
                          title: Text(context.tr('removeAds')),
                          onTap: () => showPaywall(context),
                        ),
                        ListTile(
                          leading: const Icon(Icons.restore_rounded),
                          title: Text(context.tr('restorePurchases')),
                          onTap: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final done = context.tr('restoreDone');
                            final none = context.tr('restoreNone');
                            final ok = await PurchaseService.instance.restore();
                            messenger.showSnackBar(
                              SnackBar(content: Text(ok ? done : none)),
                            );
                          },
                        ),
                      ],
                    ),
            ),
            ListTile(
              leading: const Icon(Icons.star_outline_rounded),
              title: Text(context.tr('rateApp')),
              onTap: () async {
                final review = InAppReview.instance;
                if (await review.isAvailable()) {
                  await review.requestReview();
                } else {
                  await review.openStoreListing(
                    appStoreId: AppConfig.appStoreId,
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: Text(context.tr('shareApp')),
              onTap: () {
                final box = context.findRenderObject() as RenderBox?;
                SharePlus.instance.share(
                  ShareParams(
                    text: context.tr('shareText', {
                      'name': context.tr('appName'),
                      'url': Platform.isIOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl,
                    }),
                    sharePositionOrigin: box == null
                        ? null
                        : box.localToGlobal(Offset.zero) & box.size,
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.feedback_outlined),
              title: Text(context.tr('feedback')),
              onTap: () => _feedbackSheet(context),
            ),
            ListTile(
              leading: const Icon(Icons.apps_rounded),
              title: Text(context.tr('ourApps')),
              onTap: () => _open(AppConfig.ourAppsUrl),
            ),
            ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: Text(context.tr('ourChannel')),
              subtitle: Text(context.tr('ourChannelSub')),
              onTap: () => _open(AppConfig.whatsappChannelUrl),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.tr('privacyNote'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            header(context.tr('sectionLegal')),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(context.tr('privacyPolicy')),
              onTap: () => _open(AppConfig.privacyPolicyUrl),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(context.tr('termsOfUse')),
              onTap: () => _open(AppConfig.termsOfUseUrl),
            ),
            ListTile(
              leading: const Icon(Icons.gavel_rounded),
              title: Text(context.tr('licenses')),
              onTap: () => showLicensePage(
                context: context,
                applicationName: context.tr('appName'),
              ),
            ),
            // ── Developer branding card (RoidNet standard) ──
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('developedBy'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('customAppPitch'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                _open(AppConfig.getWhatsappUrl(lang)),
                            icon: const Icon(Icons.chat_rounded, size: 18),
                            label: Text(context.tr('contactWhatsapp')),
                          ),
                          TextButton.icon(
                            onPressed: () => _open(AppConfig.roidnetUrl),
                            icon: const Icon(Icons.public_rounded, size: 18),
                            label: Text(context.tr('website')),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      FutureBuilder<PackageInfo>(
                        future: PackageInfo.fromPlatform(),
                        builder: (context, snap) => Text(
                          context.tr('version', {
                            'version': snap.hasData
                                ? '${snap.data!.version}+${snap.data!.buildNumber}'
                                : '—',
                          }),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _feedbackSheet(BuildContext context) async {
    final controller = TextEditingController();
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('feedback'),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 4,
              autofocus: true,
              decoration: InputDecoration(hintText: context.tr('feedbackHint')),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                // Feedback goes to RoidNet support email via the user's
                // mail client: no backend, no account needed.
                final uri = Uri(
                  scheme: 'mailto',
                  path: AppConfig.supportEmail,
                  queryParameters: {
                    'subject': '${AppConfig.appNameEn} feedback',
                    'body': text,
                  },
                );
                final opened = await launchUrl(uri);
                if (!context.mounted) return;
                if (!opened) {
                  // No mail client: copy the address so it is not lost.
                  await Clipboard.setData(
                    const ClipboardData(text: AppConfig.supportEmail),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        context.tr('supportCopied', {
                          'email': AppConfig.supportEmail,
                        }),
                      ),
                    ),
                  );
                  return;
                }
                Navigator.pop(context, true);
              },
              child: Text(context.tr('send')),
            ),
          ],
        ),
      ),
    );
    if (sent == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('feedbackThanks'))));
    }
  }
}
