import 'package:care_label_printer/main.dart';
import 'package:care_label_printer/widgets/label_preview_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('CareLabelApp renders default label and updates live',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CareLabelApp());
    await tester.pumpAndSettle();

    // 顶部标题与默认主用驱动徽标
    expect(find.text('服装洗水唛打印'), findsOneWidget);
    expect(find.text('番茄打印'), findsOneWidget);

    // 默认竖版标签预览内容（存在主预览与隐藏打印导出画布两个 LabelPreviewCard）
    expect(find.byType(LabelPreviewCard), findsNWidgets(2));
    expect(find.text('宽 40mm'), findsOneWidget);
    expect(find.text('Hansey'), findsWidgets);
    expect(find.text('HS-W26C466AE'), findsWidgets);
    expect(find.text('面料 100%棉'), findsWidgets);
    expect(find.text('Fabric 100% cotton'), findsWidgets);
    expect(find.text('中国制造 / Made in China'), findsWidgets);
    expect(find.text('质检：01 / QC:01'), findsWidgets);

    // 修改品牌名称后，预览实时更新
    final brandField = find.widgetWithText(TextField, 'Hansey');
    expect(brandField, findsOneWidget);
    await tester.enterText(brandField, 'NovaWear');
    await tester.pumpAndSettle();
    expect(find.text('NovaWear'), findsWidgets);

    // 切换标签宽度到 50mm，标尺实时变化
    await tester.tap(find.text('50mm'));
    await tester.pumpAndSettle();
    expect(find.text('宽 50mm'), findsOneWidget);
  });
}
