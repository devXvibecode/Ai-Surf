import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:odyssey_app/app/app.dart';
import 'package:odyssey_app/core/settings/settings_provider.dart';

class _MockSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();
}

void main() {
  setUpAll(() async {
    final dir = Directory.systemTemp.createTempSync('hive_test');
    Hive.init(dir.path);
    await Hive.openBox('conversations');
    await Hive.openBox('settings');
    await Hive.openBox('memory');
  });

  testWidgets('Home screen renders goal prompt', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _MockSettingsNotifier()),
        ],
        child: const OdysseyApp(),
      ),
    );
    expect(
      find.text('What would you like to accomplish?'),
      findsOneWidget,
    );
  });
}
