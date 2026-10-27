import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadCupertinoFonts();

  return AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      ciGoldensConfig: const CiGoldensConfig(enabled: false),
      goldenTestTheme: GoldenTestTheme(
        backgroundColor: Colors.white,
        borderColor: Colors.black12,
        nameTextStyle: const TextStyle(fontSize: 18, color: Colors.black),
      ),
    ),
    run: testMain,
  );
}

/// iOS text styles use the system fonts, which flutter_test does not ship, so
/// they render as boxes. Register Roboto from the Flutter SDK under those
/// family names instead.
Future<void> _loadCupertinoFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) return;

  final fontDir = '$flutterRoot/bin/cache/artifacts/material_fonts';
  const files = ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf'];

  for (final family in const ['CupertinoSystemText', 'CupertinoSystemDisplay']) {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = File('$fontDir/$file').readAsBytes().then(ByteData.sublistView);
      loader.addFont(bytes);
    }
    await loader.load();
  }
}
