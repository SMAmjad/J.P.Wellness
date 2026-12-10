import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

void main() {
  testWidgets('in-app messages, dialogs and bottom sheets appear', (tester) async {
    await tester.pumpWidget(GetMaterialApp(
      scaffoldMessengerKey: appMessengerKey,
      home: Scaffold(body: Column(children: [
        ElevatedButton(onPressed: () => showAppSnack('Time not available', 'probe msg', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.orange), child: const Text('snack')),
        ElevatedButton(onPressed: () => Get.dialog(const AlertDialog(title: Text('dialog ok'))), child: const Text('dialog')),
        ElevatedButton(onPressed: () => Get.defaultDialog(title: 'default ok', middleText: 'x'), child: const Text('defdialog')),
        ElevatedButton(onPressed: () => Get.bottomSheet(const Material(child: Text('sheet ok'))), child: const Text('sheet')),
      ])),
    ));
    await tester.tap(find.text('snack'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('probe msg'), findsOneWidget);
    await tester.tap(find.text('dialog'));
    await tester.pumpAndSettle();
    expect(find.text('dialog ok'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();
    await tester.tap(find.text('defdialog'));
    await tester.pumpAndSettle();
    expect(find.text('default ok'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();
    await tester.tap(find.text('sheet'));
    await tester.pumpAndSettle();
    expect(find.text('sheet ok'), findsOneWidget);
  });
}
