import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/data/repositories/in_memory_app_repository.dart';
import 'package:settliv/features/activity/presentation/activity_screen.dart';
import 'package:settliv/features/add_expense/presentation/add_expense_screen.dart';
import 'package:settliv/features/balances/presentation/balances_screen.dart';
import 'package:settliv/features/group_detail/presentation/group_detail_screen.dart';
import 'package:settliv/features/groups/presentation/groups_screen.dart';
import 'package:settliv/features/home/presentation/home_screen.dart';
import 'package:settliv/features/insights/presentation/insights_screen.dart';
import 'package:settliv/features/plan/presentation/plan_screen.dart';

Future<void> _loadBundledFonts() async {
  final families = <String, List<String>>{
    'BricolageGrotesque': [
      'assets/fonts/BricolageGrotesque-Bold.ttf',
      'assets/fonts/BricolageGrotesque-ExtraBold.ttf',
    ],
    'Sora': [
      'assets/fonts/Sora-Bold.ttf',
      'assets/fonts/Sora-ExtraBold.ttf',
    ],
    'PlusJakartaSans': [
      'assets/fonts/PlusJakartaSans-Regular.ttf',
      'assets/fonts/PlusJakartaSans-Medium.ttf',
      'assets/fonts/PlusJakartaSans-SemiBold.ttf',
      'assets/fonts/PlusJakartaSans-Bold.ttf',
    ],
  };

  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      final file = File(path);
      if (file.existsSync()) {
        final bytes = file.readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
    }
    await loader.load();
  }
}

Future<void> _captureShot(
  WidgetTester tester, {
  required String filename,
  required Widget child,
  required Size size,
  required EffectiveExperience experience,
  bool isDark = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;

  final boundaryKey = GlobalKey();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        effectiveExperienceProvider.overrideWithValue(experience),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: isDark ? AppTheme.dark() : AppTheme.light(),
        home: RepaintBoundary(
          key: boundaryKey,
          child: Scaffold(body: child),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));

  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final ui.Image image = await boundary.toImage(pixelRatio: 1.5);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final outDir = Directory('assets/landing');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);
  final outFile = File('assets/landing/$filename');
  await outFile.writeAsBytes(byteData!.buffer.asUint8List());
  expect(outFile.existsSync(), isTrue);
}

void main() {
  testWidgets('Landing product screenshots exist and meet <=300KB / <=4MB limits',
      (tester) async {
    const expectedFiles = [
      'dashboard_web.png',
      'groups_web.png',
      'group_detail_web.png',
      'quick_add_web.png',
      'paste_sms_web.png',
      'settle_up_web.png',
      'insights_web.png',
      'records_web.png',
      'budgets_web.png',
      'groups_app.png',
      'group_detail_app.png',
      'quick_add_app.png',
      'dashboard_compact.png',
      'dashboard_dark.png',
      'groups_dark.png',
    ];

    const regenerate = bool.fromEnvironment('REGENERATE_SHOTS');
    if (regenerate) {
      await _loadBundledFonts();
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final groups = container.read(appRepositoryProvider).getGroups();
      final firstGroupId = groups.isNotEmpty ? groups.first.id : 'g1';
      const webSize = Size(1200, 760);
      const mobileSize = Size(390, 844);

      await tester.runAsync(() async {
        await _captureShot(
          tester,
          filename: 'dashboard_web.png',
          child: const HomeScreen(),
          size: webSize,
          experience: EffectiveExperience.web,
        );
        await _captureShot(
          tester,
          filename: 'groups_web.png',
          child: const GroupsScreen(),
          size: webSize,
          experience: EffectiveExperience.web,
        );
        await _captureShot(
          tester,
          filename: 'group_detail_web.png',
          child: GroupDetailScreen(groupId: firstGroupId),
          size: webSize,
          experience: EffectiveExperience.web,
        );
        await _captureShot(
          tester,
          filename: 'quick_add_web.png',
          child: const AddExpenseScreen(),
          size: webSize,
          experience: EffectiveExperience.web,
        );
        await _captureShot(
          tester,
          filename: 'paste_sms_web.png',
          child: const AddExpenseScreen(),
          size: webSize,
          experience: EffectiveExperience.web,
        );
        await _captureShot(
          tester,
          filename: 'settle_up_web.png',
          child: const BalancesScreen(),
          size: webSize,
          experience: EffectiveExperience.web,
        );
        await _captureShot(
          tester,
          filename: 'insights_web.png',
          child: const InsightsScreen(),
          size: mobileSize,
          experience: EffectiveExperience.app,
        );
        await _captureShot(
          tester,
          filename: 'records_web.png',
          child: const ActivityScreen(),
          size: webSize,
          experience: EffectiveExperience.web,
        );
        await _captureShot(
          tester,
          filename: 'budgets_web.png',
          child: const PlanScreen(),
          size: webSize,
          experience: EffectiveExperience.web,
        );
        await _captureShot(
          tester,
          filename: 'groups_app.png',
          child: const GroupsScreen(),
          size: mobileSize,
          experience: EffectiveExperience.app,
        );
        await _captureShot(
          tester,
          filename: 'group_detail_app.png',
          child: GroupDetailScreen(groupId: firstGroupId),
          size: mobileSize,
          experience: EffectiveExperience.app,
        );
        await _captureShot(
          tester,
          filename: 'quick_add_app.png',
          child: const AddExpenseScreen(),
          size: mobileSize,
          experience: EffectiveExperience.app,
        );
        await _captureShot(
          tester,
          filename: 'dashboard_compact.png',
          child: const HomeScreen(),
          size: mobileSize,
          experience: EffectiveExperience.web,
        );
        await _captureShot(
          tester,
          filename: 'dashboard_dark.png',
          child: const HomeScreen(),
          size: webSize,
          experience: EffectiveExperience.web,
          isDark: true,
        );
        await _captureShot(
          tester,
          filename: 'groups_dark.png',
          child: const GroupsScreen(),
          size: webSize,
          experience: EffectiveExperience.web,
          isDark: true,
        );
      });
      tester.view.reset();
    }

    var totalBytes = 0;
    for (final name in expectedFiles) {
      final f = File('assets/landing/$name');
      expect(f.existsSync(), isTrue, reason: 'Missing $name');
      final len = f.lengthSync();
      expect(len, lessThanOrEqualTo(300 * 1024), reason: '$name too large');
      totalBytes += len;
    }
    expect(totalBytes, lessThanOrEqualTo(4 * 1024 * 1024));
  });
}
