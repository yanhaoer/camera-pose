# 拍得好看 (PaiDeHaoKan) - 女性向灵感跟拍相机 APP

> **面向中国 18–30 岁年轻女性的拍照灵感与姿势参考跟拍移动端应用**
> 
> 让不会摆姿势的女生，也能轻松拍出心仪的生活大片。日系清新生活风 + 韩系氛围感 + 轻复古胶片质感。

---

## 一、产品定位与核心价值

- **目标群体**：中国 18–30 岁年轻女性（日常打卡、一人旅行、闺蜜逛街、咖啡馆、试衣间自拍、情侣约会等）。
- **核心痛点**：普通用户面对镜头容易僵硬、缺乏动作构思、不知道如何根据光线和焦段摆姿势。
- **核心方案**：在拍照前找到心仪的样片模板，通过**实时透明叠图 (Live Ghost / Overlay Guide)** 的方式辅助用户调整姿势动作、身体朝向、画面比例与水平机位。
- **核心链路**：寻找灵感 → 选择拍照模板 → 进入跟拍相机 → 调整参考图（透明度/平移/缩放/旋转） → 快门拍摄 → 照片预览与色彩矩阵滤镜 → 保存到照片日记或分享。

---

## 二、技术栈与依赖架构

| 模块 | 技术选型 | 说明 |
| :--- | :--- | :--- |
| **开发语言与框架** | Flutter (Dart 3.x) | 跨平台高性能原生渲染 |
| **状态管理** | `flutter_riverpod: ^2.5.1` | 声明式响应式状态管理，解耦 UI 与数据流 |
| **路由导航** | `go_router: ^14.2.0` | 声明式路由，支持 ShellRoute 底部导航与参数传递 |
| **相机核心** | `camera: ^0.11.0+1` | 底层前后置摄像头调用、分辨率适配、闪光灯与快门抓取 |
| **手势与透明叠图** | Flutter Stack + Transform + Opacity | 支持平移拖动、双指捏合缩放、旋转手势与透明度滑块调节 |
| **相册选择与权限** | `image_picker` + `permission_handler` | 允许用户从本地相册导入任意参考图，严格权限申请与状态提示 |
| **照片滤镜引擎** | `ColorFiltered` + `ColorMatrixFilters` | 6 种预设色彩矩阵（日系清新、奶油暖光、复古胶片、CCD氛围、冷调街拍、自然原图） |
| **网络图片与缓存** | `cached_network_image: ^3.3.1` | 优雅图片渐显、骨架阴影占位与断网优雅回退 |
| **分享与本地存储** | `share_plus` + `path_provider` + `shared_preferences` | 系统级成片分享与本地相册/日记持久化存储 |

---

## 三、项目目录结构（Feature-First 规范）

```text
pai_de_haokan/
├── android/
│   └── app/src/main/AndroidManifest.xml      # Android 相机、存储、网络与闪光灯权限
├── ios/
│   └── Runner/Info.plist                     # iOS 相机、相册读写隐私说明文本
├── pubspec.yaml                              # 项目依赖配置
├── analysis_options.yaml                     # 代码规范与 Lint 规则
├── lib/
│   ├── main.dart                             # 应用程序入口与状态栏沉浸式配置
│   ├── app/
│   │   ├── app.dart                          # MaterialApp.router 全局配置
│   │   ├── router.dart                       # GoRouter 路由树与 5 Tab 悬浮快门导航栏
│   │   └── theme/
│   │       ├── app_colors.dart               # 奶油白/樱花粉/薰衣草紫/相机深色规范
│   │       ├── app_text_styles.dart          # 统一排版文字层级
│   │       └── app_theme.dart                # 全局日间亮色与相机沉浸式深色主题
│   ├── core/
│   │   ├── utils/
│   │   │   └── color_matrix_filters.dart     # 真实色彩矩阵滤镜算法
│   │   └── widgets/
│   │       ├── app_button.dart               # 微缩触觉反馈品牌按钮
│   │       ├── empty_placeholder.dart        # 统一优雅空状态组件
│   │       └── network_image_with_fallback.dart # 稳健网络图片加载与回退
│   ├── shared/
│   │   ├── models/                           # 核心实体：PhotoTemplate, PhotoCategory, PhotoRecord, UserProfile
│   │   ├── data/
│   │   │   ├── mock_data.dart                # 真实女性摄影场景 Mock 数据（武康路、西湖、太古里等）
│   │   │   └── mock_repositories.dart        # 抽象 Repository 层与内存持久化实现
│   │   └── providers/
│   │       └── app_providers.dart            # Riverpod Providers (模板、收藏、相册、用户资料)
│   └── features/
│       ├── home/                             # 首页：今日灵感 Banner、热门分类、双列推荐瀑布流
│       ├── discover/                         # 发现：10 大细分场景 Tab、瀑布流推荐与搜索
│       ├── template/                         # 模板详情与全局搜索：机位建议、动作拆解、相似模板、开始跟拍
│       ├── camera/                           # 跟拍相机：实时相机预览、透明图叠加手势、三分线/准星/地平线、倒计时
│       ├── result/                           # 拍摄结果：成片预览、实时滤镜切换、保存至日记、一键分享
│       ├── favorites/                        # 收藏夹：收藏模板管理、撤销与快捷跟拍
│       ├── album/                            # 照片日记：时间线归档、全屏预览、删除与分享
│       ├── profile/                          # 个人中心、资料编辑与设置页
│       └── ai_assistant/                     # AI 拍照助手：场景智能分析、动作要领拆解与相似度评分
```

---

## 四、核心功能与交互细节说明

### 1. 实时透明叠图引擎 (Overlay Guide Engine)
- **多点触控手势处理**：在 `OverlayGuideView` 中通过 `GestureDetector` 的 `onScaleStart`、`onScaleUpdate` 将 `focalPointDelta`、`details.scale` 与 `details.rotation` 统一映射到底层 `Transform` 矩阵，支持单手拖拽平移、双指任意缩放与旋转。
- **透明度实时调节**：底部浮动 Slider 允许在 `10%` 到 `100%` 之间连续调节透明度（默认初值 `45%`）。
- **显隐切换与一键复位**：支持单手一键隐藏参考图查看纯净构图，点击「复位」恢复默认缩放比例与中心对齐。
- **自定义导入**：除内置的海量摄影模板外，用户可点击顶部相册图标，使用 `image_picker` 选取小红书/Pinterest 截图作为自定义参考图。

### 2. 拍摄辅助系统 (Shooting Aids)
- **构图网格**：基于 `CustomPainter` 绘制的三分构图网格（Rule of Thirds）。
- **中心十字准星**：快速判断人物面部或眼部是否居中。
- **地平线水平仪**：两侧对齐刻度与水平虚线，辅助旅行风景人像不拍歪。
- **倒计时拍摄**：支持 `3s` / `5s` 倒计时，界面出现大字圆环倒计时动画，为单人自拍或闺蜜合影留出准备时间。
- **前后置翻转与闪光灯**：支持自动、常亮与关闭三种闪光灯模式，以及一键前后镜头切换。

### 3. 照片结果与滤镜系统 (Color Matrix Engine)
- 拍摄完成后进入结果页，采用原生 `ColorFiltered` 滤镜渲染：
  - **自然原图**：高保真原画色彩。
  - **日系清新**：暗部微提，中高光轻微泛绿蓝空气感，柔化皮肤阴影。
  - **奶油暖光**：强化温暖金黄光晕，温润日光下午茶氛围。
  - **复古胶片**：经典 Kodak/Fuji 胶片曲线，暗部泛墨绿，中调带暖红。
  - **CCD氛围**：千禧年卡片机硬核对比度与高饱和流行色。
  - **冷调街拍**：极简性冷淡蓝灰调，强调城市光影线条。
- 支持填写心情小字，一键保存至本地「照片日记」，杜绝重复保存，并支持系统级原生分享。

---

## 五、环境与启动运行指南

### 1. 推荐工作区设置
请在 IDE 中将项目根目录设置为：
```bash
/home/yhe/.gemini/antigravity/scratch/pai_de_haokan
```

### 2. 获取依赖与分析
进入项目根目录执行：
```bash
cd /home/yhe/.gemini/antigravity/scratch/pai_de_haokan
flutter pub get
flutter analyze
```

### 3. 运行调试
```bash
# 连接真实 Android / iOS 手机或打开模拟器后运行
flutter run
```

*注：本应用内置了稳健的硬件相机兼容层与仿真取景模式。若在无摄像头硬件的模拟器或开发机运行，相机页面会自动激活高仿真取景流与成片模拟生成，所有手势、网格、倒计时、快门、滤镜切换与保存流程均可 100% 连贯测试体验。*

---

## 六、系统权限配置清单

### Android (`android/app/src/main/AndroidManifest.xml`)
- `android.permission.CAMERA`：调用后置与前置摄像头进行取景与拍摄。
- `android.permission.READ_MEDIA_IMAGES` / `READ_EXTERNAL_STORAGE`：读取相册导入参考图片。
- `android.permission.WRITE_EXTERNAL_STORAGE`：保存拍摄成片到系统相册。
- `android.permission.FLASHLIGHT`：闪光灯控制。
- `android.permission.INTERNET`：加载在线灵感模板与高清示例图。

### iOS (`ios/Runner/Info.plist`)
- `NSCameraUsageDescription`：「拍得好看」需要访问您的相机，以便在拍摄时显示参考图透明叠图与实时跟拍。
- `NSPhotoLibraryUsageDescription`：「拍得好看」需要访问您的相册，用于导入自定义参考图以及浏览保存的拍摄照片。
- `NSPhotoLibraryAddUsageDescription`：「拍得好看」需要保存照片到您的系统相册中。

