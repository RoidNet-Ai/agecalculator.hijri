import 'dart:io' show Platform;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../firebase/firebase_boot.dart';
import '../l10n/strings.dart';

/// Remote version check against Firestore `config/app_control` (read only).
/// Resolution: package map, then platform map, then root fields.
class AppUpdateService {
  AppUpdateService._();
  static final AppUpdateService instance = AppUpdateService._();

  Future<void> checkForUpdates(BuildContext context) async {
    if (!FirebaseBoot.ready) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('config')
          .doc('app_control')
          .get();
      final data = doc.data();
      if (!doc.exists || data == null) return;

      final info = await PackageInfo.fromPlatform();
      final current = info.version;
      final keyUnderscore = info.packageName.replaceAll('.', '_');

      Map<String, dynamic> config = data;
      for (final k in [keyUnderscore, info.packageName, AppConfig.packageSuffix]) {
        if (data[k] is Map) {
          config = Map<String, dynamic>.from(data[k] as Map);
          break;
        }
      }
      final platformKey = Platform.isIOS ? 'ios' : 'android';
      Map<String, dynamic> platformConfig = config;
      if (config[platformKey] is Map) {
        platformConfig = Map<String, dynamic>.from(config[platformKey] as Map);
      }
      dynamic field(String key) => platformConfig[key] ?? config[key] ?? data[key];

      final latest = (field('latest_version') ?? '').toString().trim();
      final minVersion = (field('min_version') ?? '').toString().trim();
      final rawForce = field('force_update');
      final forceFalse =
          rawForce == false || rawForce?.toString().toLowerCase() == 'false';
      final forceTrue =
          rawForce == true || rawForce?.toString().toLowerCase() == 'true';
      if (latest.isEmpty || !_lower(current, latest)) return;
      final minMandatory = minVersion.isNotEmpty && _lower(current, minVersion);
      final mandatory = !forceFalse && (forceTrue || minMandatory);

      if (!context.mounted) return;
      final s = context.s;
      final lang = s.code;
      String remote(String base) =>
          (field('${base}_$lang') ?? '').toString();
      var title = remote('update_title');
      var msg = remote('update_msg');
      if (title.isEmpty) title = s.t('updateTitle');
      if (msg.isEmpty) msg = s.t('updateMsg', {'v': latest});

      final defaultUrl =
          Platform.isIOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl;
      final remoteUrl = Platform.isIOS
          ? (field('store_url_ios') ?? field('store_url'))
          : (field('store_url_android') ?? field('store_url'));
      final storeUrl = remoteUrl?.toString() ?? defaultUrl;

      if (Platform.isAndroid && mandatory) {
        try {
          final upd = await InAppUpdate.checkForUpdate();
          if (upd.updateAvailability == UpdateAvailability.updateAvailable) {
            await InAppUpdate.performImmediateUpdate();
            return;
          }
        } catch (e) {
          debugPrint('InAppUpdate failed, using dialog: $e');
        }
      }
      if (!context.mounted) return;
      _dialog(context, title, msg, storeUrl, mandatory);
    } catch (e) {
      debugPrint('AppUpdateService error: $e');
    }
  }

  bool _lower(String current, String target) {
    List<int> parts(String v) => (v.contains('+') ? v.split('+').first : v)
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    final c = parts(current), t = parts(target);
    final n = c.length > t.length ? c.length : t.length;
    for (var i = 0; i < n; i++) {
      final a = i < c.length ? c[i] : 0, b = i < t.length ? t[i] : 0;
      if (a < b) return true;
      if (a > b) return false;
    }
    return false;
  }

  void _dialog(BuildContext context, String title, String msg, String url,
      bool mandatory) {
    showDialog<void>(
      context: context,
      barrierDismissible: !mandatory,
      builder: (ctx) => PopScope(
        canPop: !mandatory,
        child: AlertDialog(
          title: Text(title),
          content: Text(msg),
          actions: [
            if (!mandatory)
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ctx.tr('updateLater')),
              ),
            FilledButton(
              onPressed: () async {
                final uri = Uri.parse(url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: Text(ctx.tr('updateNow')),
            ),
          ],
        ),
      ),
    );
  }
}
