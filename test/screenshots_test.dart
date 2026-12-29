import 'dart:io';
import 'dart:ui' as ui;

import 'package:finora/features/transactions/data/transaction_repository.dart';
import 'package:finora/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadFont(String family, List<String> files) async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      File('$root/bin/cache/artifacts/material_fonts/$file')
          .readAsBytes()
          .then(ByteData.sublistView),
    );
  }
  await loader.load();
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('docs/screenshots/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  final captureEnabled = Platform.environment['CAPTURE_SCREENSHOTS'] == '1';
  testWidgets('capture dashboard and transaction form', (tester) async {
    await tester.runAsync(() async {
      await _loadFont('Roboto', [
        'Roboto-Regular.ttf',
        'Roboto-Medium.ttf',
        'Roboto-Bold.ttf',
      ]);
      await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
      await Directory('docs/screenshots').create(recursive: true);
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: FinoraApp(repository: DemoTransactionRepository()),
      ),
    );
    await tester.pumpAndSettle();
    await _capture(tester, key, 'dashboard');
    await tester.tap(find.text('Add transaction'));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'transaction-entry');

    await tester.ensureVisible(find.text('Review receipt'));
    await tester.tap(find.text('Review receipt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use sample receipt'));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'receipt');
    await tester.tap(find.text('Review & edit transaction'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    for (final tab in ['Transactions', 'Budget', 'Analysis']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      await _capture(tester, key, tab.toLowerCase());
    }
  }, skip: !captureEnabled);
}
