import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// نموذج بيانات الإصدار المنشور على GitHub Releases
class AppReleaseInfo {
  final String tagName;
  final String version;
  final String name;
  final String changelog;
  final DateTime? publishedAt;
  final String htmlUrl;
  final String downloadUrl;

  const AppReleaseInfo({
    required this.tagName,
    required this.version,
    required this.name,
    required this.changelog,
    required this.publishedAt,
    required this.htmlUrl,
    required this.downloadUrl,
  });

  factory AppReleaseInfo.fromJson(Map<String, dynamic> json) {
    final rawTag = json['tag_name'] as String? ?? '';
    // تنظيف بادئة 'v' أو 'V' والمسافات للحصول على رقم الإصدار النقي
    final cleanVer = rawTag.trim().replaceFirst(RegExp(r'^[vV]'), '');

    final releaseName = json['name'] as String? ?? rawTag;
    final body = json['body'] as String? ?? 'لا توجد ملاحظات إصدار متاحة.';
    final html = json['html_url'] as String? ?? '';

    DateTime? published;
    if (json['published_at'] != null) {
      try {
        published = DateTime.parse(json['published_at']);
      } catch (_) {}
    }

    // استخراج أفضل رابط تنزيل مباشر من قائمة الأصول (Assets)
    String directDownload = html;
    final assets = json['assets'] as List<dynamic>?;
    if (assets != null && assets.isNotEmpty) {
      // البحث عن ملفات apk للأندرويد أو exe للويندوز أو zip
      String? matchedAssetUrl;
      for (final asset in assets) {
        final download = asset['browser_download_url'] as String?;
        final name = (asset['name'] as String? ?? '').toLowerCase();

        if (download != null && download.isNotEmpty) {
          if (!kIsWeb && Platform.isAndroid && name.endsWith('.apk')) {
            matchedAssetUrl = download;
            break;
          } else if (!kIsWeb && Platform.isWindows && (name.endsWith('.exe') || name.endsWith('.zip'))) {
            matchedAssetUrl = download;
            break;
          } else {
            // كخيار أولي لأي ملف مرفوع
            matchedAssetUrl ??= download;
          }
        }
      }
      if (matchedAssetUrl != null) {
        directDownload = matchedAssetUrl;
      }
    }

    return AppReleaseInfo(
      tagName: rawTag,
      version: cleanVer.isEmpty ? rawTag : cleanVer,
      name: releaseName.isEmpty ? 'تحديث جديد' : releaseName,
      changelog: body,
      publishedAt: published,
      htmlUrl: html,
      downloadUrl: directDownload,
    );
  }
}

/// نتيجة فحص التحديثات
enum UpdateStatus {
  updateAvailable,
  upToDate,
  error,
}

class UpdateCheckResult {
  final UpdateStatus status;
  final String currentVersion;
  final AppReleaseInfo? latestRelease;
  final String? errorMessage;

  const UpdateCheckResult({
    required this.status,
    required this.currentVersion,
    this.latestRelease,
    this.errorMessage,
  });
}

/// الخدمة المسؤولة عن فحص وجلب التحديثات من GitHub
class UpdateService {
  static const String defaultOwner = 'IbrIx-ibra7im';
  static const String defaultRepo = 'RafiqAltaalib';
  static const String prefAutoCheckKey = 'pref_auto_check_updates_enabled';
  static const String latestApkDownloadUrl =
      'https://github.com/IbrIx-ibra7im/RafiqAltaalib/releases/download/v1.0.1/RafiqAltaalib-v1.0.1.apk';
  static const String latestReleasePageUrl =
      'https://github.com/IbrIx-ibra7im/RafiqAltaalib/releases/latest';

  final String owner;
  final String repo;

  UpdateService({
    this.owner = defaultOwner,
    this.repo = defaultRepo,
  });

  /// فحص توفر تحديث جديد بمقارنة الإصدار المثبت مع أحدث إصدار على GitHub
  Future<UpdateCheckResult> checkForUpdate() async {
    try {
      // 1. قراءة بيانات الإصدار الحالي المثبت
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      // 2. استدعاء واجهة GitHub Releases API
      final url = Uri.parse('https://api.github.com/repos/$owner/$repo/releases/latest');
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/vnd.github.v3+json',
          'User-Agent': 'UniMate-PlantTaxonomy-App',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final latestRelease = AppReleaseInfo.fromJson(data);

        // 3. مقارنة الإصدارات باستخدام خوارزمية SemVer
        final isNewer = isVersionNewer(
          currentVersion: currentVersion,
          latestVersion: latestRelease.version,
        );

        if (isNewer) {
          return UpdateCheckResult(
            status: UpdateStatus.updateAvailable,
            currentVersion: currentVersion,
            latestRelease: latestRelease,
          );
        } else {
          return UpdateCheckResult(
            status: UpdateStatus.upToDate,
            currentVersion: currentVersion,
            latestRelease: latestRelease,
          );
        }
      } else if (response.statusCode == 404) {
        return UpdateCheckResult(
          status: UpdateStatus.upToDate,
          currentVersion: currentVersion,
          errorMessage: 'لم يتم نشر أي إصدارات بعد على مستودع GitHub.',
        );
      } else {
        return UpdateCheckResult(
          status: UpdateStatus.error,
          currentVersion: currentVersion,
          errorMessage: 'فشل الاتصال بخادم التحديثات (رمز الحالة: ${response.statusCode})',
        );
      }
    } catch (e) {
      return UpdateCheckResult(
        status: UpdateStatus.error,
        currentVersion: '1.0.0',
        errorMessage: 'تعذر التحقق من التحديثات: تأكد من اتصالك بالإنترنت.',
      );
    }
  }

  /// خوارزمية مقارنة الإصدارات الدقيقة (Semantic Versioning: Major.Minor.Patch)
  /// تعيد true إذا كان latestVersion أحدث من currentVersion
  static bool isVersionNewer({
    required String currentVersion,
    required String latestVersion,
  }) {
    final currParts = _parseVersion(currentVersion);
    final latestParts = _parseVersion(latestVersion);

    final maxLength = currParts.length > latestParts.length ? currParts.length : latestParts.length;

    for (int i = 0; i < maxLength; i++) {
      final curr = i < currParts.length ? currParts[i] : 0;
      final latest = i < latestParts.length ? latestParts[i] : 0;

      if (latest > curr) return true;
      if (latest < curr) return false;
    }

    return false;
  }

  static List<int> _parseVersion(String version) {
    // تنظيف البادئات والمسافات وفصل رقم البناء إن وجد
    final cleaned = version.trim().replaceFirst(RegExp(r'^[vV]'), '');
    final mainVersion = cleaned.split('+').first; // إزالة build metadata إن وجد
    final parts = mainVersion.split('.');

    final result = <int>[];
    for (final p in parts) {
      final num = int.tryParse(RegExp(r'\d+').stringMatch(p) ?? '0') ?? 0;
      result.add(num);
    }
    return result;
  }

  /// فتح رابط التنزيل المباشر أو صفحة الإصدار في المتصفح الخارجي
  static Future<bool> launchUpdateUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// قراءة إعداد الفحص التلقائي عند الإقلاع
  static Future<bool> isAutoCheckEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(prefAutoCheckKey) ?? true; // مفعّل افتراضياً
  }

  /// تعديل وحفظ إعداد الفحص التلقائي
  static Future<void> setAutoCheckEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefAutoCheckKey, enabled);
  }
}
