import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

class UpdateChecker {
  static const String _packageName = 'com.yourcompany.babyfoodessentials'; // ← غيّر ده
  static const String _playStoreUrl =
      'https://play.google.com/store/apps/details?id=$_packageName';

  void listenToConnection(BuildContext context) {
    Connectivity().onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      final bool isConnected = results.contains(ConnectivityResult.mobile) ||
          results.contains(ConnectivityResult.wifi);
      if (isConnected) {
        _checkForUpdate(context);
      }
    });
  }

  Future<void> _checkForUpdate(BuildContext context) async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      final String currentVersion = packageInfo.version;

      final String? latestVersion = await _fetchLatestVersionFromPlayStore();
      if (latestVersion == null) return;

      final bool shouldShow = await _checkIfTimeoutPassed(latestVersion);

      if (_isNewVersion(currentVersion, latestVersion) && shouldShow) {
        if (context.mounted) {
          _showUpdateDialog(context, latestVersion);
        }
      }
    } catch (e) {
      debugPrint("UpdateChecker error: $e");
    }
  }

  Future<String?> _fetchLatestVersionFromPlayStore() async {
    try {
      final response = await http
          .get(Uri.parse(_playStoreUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final RegExp versionRegex = RegExp(r'\[\[\["(\d+\.\d+\.\d+)"]]]');
      final Match? match = versionRegex.firstMatch(response.body);

      return match?.group(1);
    } catch (e) {
      debugPrint("Failed to fetch Play Store version: $e");
      return null;
    }
  }

  Future<bool> _checkIfTimeoutPassed(String latestVersion) async {
    final prefs = await SharedPreferences.getInstance();
    final String? dismissedTimeString =
        prefs.getString('dismissed_time_$latestVersion');

    if (dismissedTimeString == null) return true;

    final DateTime dismissedTime = DateTime.parse(dismissedTimeString);
    final int daysDiff = DateTime.now().difference(dismissedTime).inDays;

    return daysDiff >= 3;
  }

  bool _isNewVersion(String current, String latest) {
    final List<int> currentParts = current.split('.').map(int.parse).toList();
    final List<int> latestParts = latest.split('.').map(int.parse).toList();

    for (int i = 0; i < latestParts.length; i++) {
      final int c = i < currentParts.length ? currentParts[i] : 0;
      if (latestParts[i] > c) return true;
      if (latestParts[i] < c) return false;
    }
    return false;
  }

  void _showUpdateDialog(BuildContext context, String latestVersion) {
    final bool isEnglish =
        Localizations.localeOf(context).languageCode == 'en';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            isEnglish ? "New Update Available 🎉" : "تحديث جديد متاح 🎉",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            isEnglish
                ? "Version $latestVersion is now available with improvements and new features."
                : "الإصدار $latestVersion متاح الآن بتحسينات وميزات جديدة.",
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(
                  'dismissed_time_$latestVersion',
                  DateTime.now().toIso8601String(),
                );
                Navigator.of(ctx).pop();
              },
              child: Text(isEnglish ? "Remind Me Later" : "تذكيري لاحقاً"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              onPressed: () async {
                // ✅ احفظ الوقت عند الموافقة كمان
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(
                  'dismissed_time_$latestVersion',
                  DateTime.now().toIso8601String(),
                );

                final Uri url = Uri.parse(_playStoreUrl);
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                }
                Navigator.of(ctx).pop();
              },
              child: Text(
                isEnglish ? "Update Now" : "تحديث الآن",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}