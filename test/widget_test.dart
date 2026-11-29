import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_app/main.dart';
import 'package:my_app/services/update_service.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    PackageInfo.setMockInitialValues(
      appName: 'UniMate',
      packageName: 'com.example.appUniMate',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    SharedPreferences.setMockInitialValues({
      UpdateService.prefAutoCheckKey: true,
    });
  });

  test('SemVer Version comparison tests', () {
    // 1.1.0 is newer than 1.0.0
    expect(
      UpdateService.isVersionNewer(currentVersion: '1.0.0', latestVersion: '1.1.0'),
      isTrue,
    );
    // v2.0.0 with prefix is newer than 1.9.9
    expect(
      UpdateService.isVersionNewer(currentVersion: '1.9.9', latestVersion: 'v2.0.0'),
      isTrue,
    );
    // Same version is not newer
    expect(
      UpdateService.isVersionNewer(currentVersion: '1.0.0', latestVersion: '1.0.0'),
      isFalse,
    );
    // Lower version is not newer
    expect(
      UpdateService.isVersionNewer(currentVersion: '1.2.0', latestVersion: '1.1.5'),
      isFalse,
    );
    // Minor increment
    expect(
      UpdateService.isVersionNewer(currentVersion: '1.0.0', latestVersion: '1.0.1'),
      isTrue,
    );
  });

  testWidgets('Rafiq App loads smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'is_logged_in': false});
    await tester.pumpWidget(const RafiqApp());
    await tester.pump();
    expect(find.text('رفيق الطالب'), findsWidgets);
  });
}
