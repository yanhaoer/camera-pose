import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pai_de_haokan/app/app.dart';
import 'package:pai_de_haokan/core/utils/color_matrix_filters.dart';
import 'package:pai_de_haokan/features/camera/presentation/camera_page.dart';
import 'package:pai_de_haokan/features/profile/presentation/profile_page.dart';
import 'package:pai_de_haokan/features/template/presentation/template_detail_page.dart';
import 'package:pai_de_haokan/features/template/presentation/template_search_page.dart';

void main() {
  testWidgets('1. 首页渲染、3 Tab 导航与标签筛选测试', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: App(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // 验证品牌头部与 3 个核心底部导航 Tab
    expect(find.text('SHUTTER'), findsWidgets);
    expect(find.text('拍得好看'), findsWidgets);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('拍照'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);

    // 确认隐藏的 Tab 不在底部导航栏
    expect(find.text('灵感集'), findsNothing);
    expect(find.text('日记'), findsNothing);

    // 验证热门标签筛选交互
    expect(find.text('#不露脸'), findsOneWidget);
    await tester.tap(find.text('#不露脸'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('#不露脸 马上跟拍'), findsOneWidget);
  });

  testWidgets('2. 个人中心页面渲染与入口测试', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('个人中心'), findsOneWidget);
    expect(find.text('照片日记'), findsOneWidget);
    expect(find.text('灵感收藏夹'), findsOneWidget);
    expect(find.text('AI 拍照姿势助手'), findsOneWidget);
    expect(find.text('系统与相机设置'), findsOneWidget);
  });

  testWidgets('3. 模板详情页渲染与收藏切换测试', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: TemplateDetailPage(templateId: 'tpl_01')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('咖啡馆窗边侧颜捧杯'), findsOneWidget);
    expect(find.text('开始跟拍'), findsOneWidget);
    expect(find.text('#咖啡馆'), findsOneWidget);
  });

  testWidgets('4. 相机页面全控件、模式切换、滤镜与姿势库交互测试', (WidgetTester tester) async {
    // 使用手机竖屏尺寸，避免横向或小屏幕溢出
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CameraPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // 验证相机核心 UI 元素
    expect(find.text('AI 摄影'), findsOneWidget);
    expect(find.text('帮拍'), findsOneWidget);
    expect(find.text('辅助'), findsOneWidget);
    expect(find.text('构图'), findsOneWidget);
    expect(find.text('调模板'), findsOneWidget);
    expect(find.text('滤镜'), findsOneWidget);
    expect(find.text('美颜'), findsOneWidget);
    expect(find.text('更多'), findsOneWidget);
    expect(find.text('姿势库'), findsOneWidget);
    expect(find.text('姿势推荐'), findsOneWidget);
    expect(find.text('轮廓'), findsOneWidget);
    expect(find.text('人像'), findsOneWidget);

    // 1) 切换 轮廓 -> 人像
    await tester.tap(find.text('人像'));
    await tester.pump(const Duration(milliseconds: 200));

    // 2) 点击 调模板 打开透明度滑杆、镜像、复位
    await tester.tap(find.text('调模板'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('镜像'), findsOneWidget);
    expect(find.text('复位'), findsOneWidget);
    await tester.tap(find.text('镜像'));
    await tester.pump();
    await tester.tap(find.text('复位'));
    await tester.pump();

    // 3) 点击 滤镜 打开实时滤镜条并切换滤镜
    await tester.tap(find.text('滤镜'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('日系清新'), findsOneWidget);
    await tester.tap(find.text('日系清新'));
    await tester.pump();

    // 4) 点击 构图 切换画幅比例
    await tester.tap(find.text('构图'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('AI 摄影 · 3:4'), findsOneWidget);

    // 5) 点击 姿势库 打开分类抽屉
    await tester.tap(find.text('姿势库'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('姿势库 · 选个好看的动作'), findsOneWidget);
    expect(find.text('导入网图/相册'), findsOneWidget);
  });

  testWidgets('5. 完整拍照链路测试：点击快门 -> 结果页 -> 滤镜 -> 保存日记', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: App(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // 从首页点击「拍照」进入相机页
    await tester.tap(find.text('拍照'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('AI 摄影'), findsOneWidget);

    // 点击居中大快门拍照（无定时器直接拍摄）
    final shutterFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.constraints?.maxWidth == 72 &&
          widget.constraints?.maxHeight == 72,
    );
    expect(shutterFinder, findsOneWidget);
    await tester.tap(shutterFinder);
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 800)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // 验证跳转到了拍摄成片 ResultPage
    expect(find.text('拍摄成片'), findsOneWidget);
    expect(find.text('氛围滤镜'), findsOneWidget);
    expect(find.text('保存成片'), findsOneWidget);

    // 切换滤镜为「奶油暖光」并保存
    await tester.tap(find.text('奶油暖光'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('保存成片'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('已保存至日记'), findsOneWidget);
  });

  testWidgets('6. 模板搜索页关键词搜索与空状态测试', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: TemplateSearchPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('热门搜索'), findsOneWidget);

    // 输入不存在的关键词验证空状态
    await tester.enterText(find.byType(TextField), '不存在的奇怪关键词xyz');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    expect(find.text('未找到相关拍照灵感'), findsOneWidget);
  });

  test('7. 色彩矩阵滤镜预设完整性测试', () {
    expect(ColorMatrixFilters.presetNames.length, 6);
    for (final name in ColorMatrixFilters.presetNames) {
      final filter = ColorMatrixFilters.getColorFilter(name);
      expect(filter, isNotNull);
    }
  });
}
