import 'package:flutter/material.dart';

/// 设计规范颜色常量（韩系极简潮流生活馆风格 + SHUTTER 视觉语言）
class AppColors {
  // 基础底色：极简纯净明亮黑白基底
  static const Color background = Color(0xFFFFFFFF);        // 主背景（纯净白）
  static const Color backgroundAlt = Color(0xFFF7F7F8);     // 浅灰背景 / Banner 底色
  static const Color cardBackground = Color(0xFFFFFFFF);    // 卡片背景
  static const Color bannerBg = Color(0xFFF5F6F8);          // 顶部主视觉卡片底色

  // 品牌核心与强调色
  static const Color brandDark = Color(0xFF111111);         // 极简深黑
  static const Color brandPink = Color(0xFFE8BFC7);         // 柔和樱花粉
  static const Color lightPink = Color(0xFFF9EBED);         // 浅粉背景
  static const Color brandBlack = Color(0xFF111111);        // 纯黑强调

  // 文字颜色
  static const Color textPrimary = Color(0xFF111111);       // 主文字（极深墨黑）
  static const Color textSecondary = Color(0xFF787878);     // 次级文字（中性灰）
  static const Color textMuted = Color(0xFFA1A1AA);         // 弱化辅助字（浅灰）
  
  // 边框与分割线
  static const Color divider = Color(0xFFF0F0F2);           // 分割线
  static const Color borderLight = Color(0xFFE5E7EB);       // 浅边框（标签未选中态）
  static const Color borderDark = Color(0xFF111111);        // 选中态黑边框

  // SHUTTER 俏皮马卡龙贴纸点缀色 (Stickers)
  static const Color stickerMint = Color(0xFFA3EBB1);       // 嫩绿圆点贴纸
  static const Color stickerBlue = Color(0xFFBAE6FD);       // 冰蓝圆点贴纸
  static const Color stickerPurple = Color(0xFFE9D5FF);     // 浅紫圆点贴纸
  static const Color stickerPink = Color(0xFFFBCFE8);       // 浅粉爱心贴纸
  static const Color stickerYellow = Color(0xFFFEF08A);     // 鹅黄贴纸

  // 状态颜色
  static const Color tagBg = Color(0xFFF5F5F7);             // 标签默认灰底
  static const Color success = Color(0xFF52C41A);           // 成功绿
  static const Color error = Color(0xFFFF4D4F);             // 报警红
  static const Color auxiliaryPurple = Color(0xFFD9CCE5);   // 辅助紫色

  // 相机沉浸式专属深色主题
  static const Color cameraBg = Color(0xFF111114);
  static const Color cameraSurface = Color(0xFF1D1D22);
  static const Color cameraOverlay = Color(0x99000000);
  static const Color cameraActive = Color(0xFFFFFFFF);
  static const Color cameraControlBg = Color(0x40FFFFFF);
}
