import 'package:do_x/gen/assets.gen.dart';
import 'package:do_x/widgets/chicken_add_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('disabled chicken add icon is visibly dimmed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChickenAddIcon(icon: Assets.images.chickCute, enabled: false),
      ),
    );

    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.38);
  });
}
