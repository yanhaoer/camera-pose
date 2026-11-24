import 'package:flutter/material.dart';

/// 真实可运行的色彩矩阵滤镜算法
class ColorMatrixFilters {
  /// 预设滤镜列表
  static const List<String> presetNames = [
    '自然原图',
    '日系清新',
    '奶油暖光',
    '复古胶片',
    'CCD氛围',
    '冷调街拍',
  ];

  /// 根据名称获取色彩矩阵
  static ColorFilter getColorFilter(String filterName) {
    final matrix = _getMatrix(filterName);
    return ColorFilter.matrix(matrix);
  }

  static List<double> _getMatrix(String filterName) {
    switch (filterName) {
      case '日系清新':
        // 提亮暗部、略微降对比、微增绿蓝粉柔和度（空气感）
        return <double>[
          1.05, 0.05, 0.02, 0, 15, // R
          0.02, 1.08, 0.02, 0, 15, // G
          0.01, 0.02, 1.10, 0, 20, // B
          0,    0,    0,    1, 0,  // A
        ];

      case '奶油暖光':
        // 增强暖黄色调、提升中高光亮度、降低冷色（温润日光）
        return <double>[
          1.15, 0.06, 0.02, 0, 18, // R
          0.05, 1.08, 0.02, 0, 12, // G
          0.02, 0.04, 0.90, 0, -5, // B
          0,    0,    0,    1, 0,  // A
        ];

      case '复古胶片':
        // 柯达/富士经典胶片感：暗部泛绿，中调带暖红，轻微颗粒对比
        return <double>[
          1.12, 0.08, 0.00, 0, 8,  // R
          0.02, 1.04, 0.04, 0, 10, // G
          0.03, 0.03, 0.88, 0, -10,// B
          0,    0,    0,    1, 0,  // A
        ];

      case 'CCD氛围':
        // 早期千禧年小卡片机质感：对比度拉大、饱和度增强、冷白闪光硬朗
        return <double>[
          1.25, -0.05, -0.05, 0, 10, // R
          -0.05, 1.25, -0.05, 0, 10, // G
          -0.05, -0.05, 1.28, 0, 12, // B
          0,     0,     0,    1, 0,  // A
        ];

      case '冷调街拍':
        // 降暖调、增强青蓝、加深阴影层次、极简性冷淡现代感
        return <double>[
          0.92, 0.02, 0.02, 0, -5,  // R
          0.02, 0.98, 0.02, 0, -2,  // G
          0.04, 0.06, 1.20, 0, 16,  // B
          0,    0,    0,    1, 0,   // A
        ];

      case '自然原图':
      default:
        // 单位矩阵（无改变）
        return <double>[
          1, 0, 0, 0, 0,
          0, 1, 0, 0, 0,
          0, 0, 1, 0, 0,
          0, 0, 0, 1, 0,
        ];
    }
  }
}

