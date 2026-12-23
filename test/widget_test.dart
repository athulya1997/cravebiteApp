import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cravebite/app.dart';
import 'package:cravebite/core/services/storage_service.dart';

void main() {
  testWidgets('CraveBite app boots with splash screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();

    await tester.pumpWidget(const ProviderScope(child: CraveBiteApp()));
    expect(find.text('CraveBite'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
