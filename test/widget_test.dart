import 'package:flutter_test/flutter_test.dart';
import 'package:magic_star_house/app.dart';
import 'package:magic_star_house/core/services/storage_service.dart';

void main() {
  testWidgets('MagicStarHouseApp renders home screen', (tester) async {
    final controller = AppController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(MagicStarHouseApp(controller: controller));

    expect(find.text('✨ 魔法星光小屋'), findsOneWidget);
    expect(find.text('🧮 数学魔法城堡'), findsOneWidget);
    expect(find.text('🚂 拼音魔法小火车'), findsOneWidget);
  });
}
