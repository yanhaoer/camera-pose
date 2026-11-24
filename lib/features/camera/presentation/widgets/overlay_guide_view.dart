import 'dart:io';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/network_image_with_fallback.dart';

/// 参考图透明叠加交互层：支持平移、双指缩放、旋转手势与透明度动态调节
class OverlayGuideView extends StatefulWidget {
  final String? referenceImageUrl;
  final double opacity;
  final bool isVisible;
  final VoidCallback onResetTransform;

  const OverlayGuideView({
    super.key,
    required this.referenceImageUrl,
    required this.opacity,
    this.isVisible = true,
    required this.onResetTransform,
  });

  @override
  State<OverlayGuideView> createState() => OverlayGuideViewState();
}

class OverlayGuideViewState extends State<OverlayGuideView> {
  // 手势状态
  Offset _offset = Offset.zero;
  double _scale = 1.0;
  double _rotation = 0.0;

  // 手势追踪临时变量
  late Offset _startOffset;
  late double _startScale;
  late double _startRotation;

  /// 供外部调用的重置姿势函数
  void resetTransform() {
    setState(() {
      _offset = Offset.zero;
      _scale = 1.0;
      _rotation = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.referenceImageUrl == null || !widget.isVisible) {
      return const SizedBox.shrink();
    }

    final isLocalFile = !widget.referenceImageUrl!.startsWith('http://') &&
        !widget.referenceImageUrl!.startsWith('https://');

    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onScaleStart: (details) {
          _startOffset = _offset;
          _startScale = _scale;
          _startRotation = _rotation;
        },
        onScaleUpdate: (details) {
          setState(() {
            _offset = _startOffset + details.focalPointDelta;
            _scale = (_startScale * details.scale).clamp(0.4, 3.5);
            _rotation = _startRotation + details.rotation;
          });
        },
        child: Center(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..translate(_offset.dx, _offset.dy)
              ..scale(_scale)
              ..rotateZ(_rotation),
            child: Opacity(
              opacity: widget.opacity.clamp(0.05, 1.0),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.88,
                  maxHeight: MediaQuery.of(context).size.height * 0.72,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.brandPink.withOpacity(0.6),
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: isLocalFile
                    ? Image.file(
                        File(widget.referenceImageUrl!),
                        fit: BoxFit.contain,
                      )
                    : NetworkImageWithFallback(
                        imageUrl: widget.referenceImageUrl!,
                        fit: BoxFit.contain,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

