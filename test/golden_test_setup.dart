import 'package:alchemist/alchemist.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' as test;
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:meta/meta.dart';

enum _Theme { light, dark }

abstract interface class _Device {
  static const iphoneSE = Device(
    size: Size(320.0, 568.0),
    name: 'iphoneSE',
    safeArea: .only(top: 20),
  );

  static const iphone12 = Device(
    size: Size(428.0, 926.0),
    name: 'iphone12',
    safeArea: .only(top: 47.0, bottom: 34.0),
  );
}

@isTestGroup
void appGoldenTest(
  String title, {
  required String fileName,
  required WidgetBuilder builder,
  bool async = false,
  PumpAction pumpBeforeTest = onlyPumpAndSettle,
  VoidCallback? setUp,
  VoidCallback? tearDown,
  Interaction? whilePerforming,
  TargetPlatform? platform,
}) {
  test.group(title, () {
    test.setUp(() {
      debugDefaultTargetPlatformOverride = platform;
      setUp?.call();
    });
    test.tearDown(() {
      tearDown?.call();
      debugDefaultTargetPlatformOverride = null;
    });

    goldenTest(
      'Wanderlist - $title',
      fileName: fileName,
      builder: _buildScenarios(
        child: Builder(builder: builder),
        platform: platform,
      ),
      pumpBeforeTest: pumpBeforeTest,
      // flutter_test fails the test if a debug override is still set when the
      // body ends, which is before any tearDown runs. The golden runner calls
      // the returned cleanup at the very end of the body, so reset it there.
      whilePerforming: (tester) async {
        final cleanup = await whilePerforming?.call(tester);
        return () async {
          await cleanup?.call();
          debugDefaultTargetPlatformOverride = null;
        };
      },
      pumpWidget: async ? onlyPumpAsyncWidget : onlyPumpWidget,
    );
  });
}

Future<void> onlyPumpAsyncWidget(test.WidgetTester tester, Widget widget) =>
    tester.runAsync(() => tester.pumpWidget(widget));

ValueGetter<Widget> _buildScenarios({required Widget child, TargetPlatform? platform}) {
  final children = <Widget>[
    for (final device in [_Device.iphoneSE, _Device.iphone12])
      for (final theme in _Theme.values)
        Center(
          child: GoldenTestScenario.withTextScaleFactor(
            name: '$theme - ${device.name} (${device.textScale})',
            textScaler: .linear(device.textScale),
            constraints: .tight(device.size),
            child: MaterialApp(
              theme: (switch (theme) {
                _Theme.dark => ThemeData.dark(),
                _Theme.light => ThemeData.light(),
              }).copyWith(platform: platform),
              home: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(size: device.size),
                  child: child,
                ),
              ),
            ),
          ),
        ),
  ];

  return () => GoldenTestGroup(columns: 2, children: children);
}
