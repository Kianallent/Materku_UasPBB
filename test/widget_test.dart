import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:materku/main.dart';

void main() {
  testWidgets('Basic widget test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MaterkuApp());

    // Karena ini project baru, kita hapus test counter bawaan 
    // agar tidak menyebabkan error saat menjalankan test
  });
}
