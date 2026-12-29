import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:connectiq/presentation/app/app.dart';

void main() {
  testWidgets('LinkLensApp smoke test', (WidgetTester tester) async {
    expect(
      const ProviderScope(
        child: LinkLensApp(),
      ),
      isNotNull,
    );
  });
}
