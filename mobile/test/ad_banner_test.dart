import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mototeca/app/flavor.dart';
import 'package:mototeca/theme.dart';
import 'package:mototeca/widgets/ad_banner.dart';

Future<void> pumpBanner(
  WidgetTester tester,
  AppFlavor flavor, {
  bool enabled = true,
}) {
  return tester.pumpWidget(
    AppFlavorScope(
      flavor: flavor,
      child: MaterialApp(
        theme: buildMototecaTheme(),
        home: Scaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar: AdBanner(enabled: enabled),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('rider banner waits for its ad, then rotates every minute', (
    tester,
  ) async {
    await pumpBanner(tester, AppFlavor.rider);
    expect(find.bySemanticsLabel('Anúncio'), findsNothing);

    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('Capacetes e jaquetas'), findsOneWidget);

    await tester.pump(AdBanner.refresh);
    expect(find.text('Seguro para sua moto'), findsOneWidget);

    await tester.tap(find.text('Abrir'));
    await tester.pump();
    expect(
      find.text('Anúncio simulado: nenhum link é aberto.'),
      findsOneWidget,
    );
  });

  testWidgets('workshop app and builds without the flag show no banner', (
    tester,
  ) async {
    await pumpBanner(tester, AppFlavor.shop);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Abrir'), findsNothing);

    await pumpBanner(tester, AppFlavor.rider, enabled: false);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Abrir'), findsNothing);
  });
}
