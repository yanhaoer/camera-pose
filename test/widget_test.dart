import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pai_de_haokan/app/app.dart';

void main() {
  testWidgets('SHUTTER 拍得好看 App 启动加载测试', (WidgetTester tester) async {
    // 构建应用并触发第一帧
    await tester.pumpWidget(
      const ProviderScope(
        child: App(),
      ),
    );

    // 触发定时刷新推进时间
    await tester.pump(const Duration(milliseconds: 300));

    // 验证首页核心品牌文案存在
    expect(find.text('SHUTTER'), findsWidgets);
  });
}
