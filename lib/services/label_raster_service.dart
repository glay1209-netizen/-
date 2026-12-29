import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// 1-bit 黑白光栅位图结果（供 TSPL / CPCL / 热敏打印机使用）
class MonochromeBitmap {
  const MonochromeBitmap({
    required this.widthPx,
    required this.heightPx,
    required this.bytesPerRow,
    required this.data,
    required this.heightMm,
  });

  final int widthPx;
  final int heightPx;
  final int bytesPerRow;
  final Uint8List data;
  final int heightMm;
}

/// 标签高清图像与黑白点阵导出服务
class LabelRasterService {
  LabelRasterService._();

  /// 将毫米宽度换算为 8 的整数倍像素宽（TSPL/CPCL BITMAP 字节对齐要求）
  static int mmToAlignedDots(int widthMm, int dpi) {
    final raw = (widthMm * dpi / 25.4).round();
    final aligned = ((raw + 7) ~/ 8) * 8;
    return aligned.clamp(120, 1200);
  }

  /// 从 RepaintBoundary 截取高清 PNG 字节（适合分享至「番茄打印」App 或系统打印）
  static Future<Uint8List> capturePng({
    required GlobalKey boundaryKey,
    required int targetWidthMm,
    required int dpi,
  }) async {
    final boundary = boundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('预览画面尚未完成渲染，请稍后再试');
    }

    final logicalWidth = boundary.size.width;
    final targetWidthPx = mmToAlignedDots(targetWidthMm, dpi);
    final pixelRatio = (targetWidthPx / logicalWidth).clamp(1.0, 6.0);

    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) {
      throw StateError('生成标签图片失败');
    }
    return byteData.buffer.asUint8List();
  }

  /// 从 RepaintBoundary 截取并转换为 1-bit 黑白点阵数据（用于 TSPL / CPCL）
  static Future<MonochromeBitmap> captureMonochrome({
    required GlobalKey boundaryKey,
    required int targetWidthMm,
    required int dpi,
    int threshold = 180,
    bool invertBits = false,
  }) async {
    final boundary = boundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('预览画面尚未完成渲染，请稍后再试');
    }

    final logicalWidth = boundary.size.width;
    final targetWidthPx = mmToAlignedDots(targetWidthMm, dpi);
    final pixelRatio = (targetWidthPx / logicalWidth).clamp(1.0, 6.0);

    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final rgbaData =
        await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final rawW = image.width;
    final rawH = image.height;
    image.dispose();

    if (rgbaData == null) {
      throw StateError('读取标签像素失败');
    }

    final bytesPerRow = (rawW + 7) ~/ 8;
    final out = Uint8List(bytesPerRow * rawH);
    final pixels = rgbaData.buffer.asUint8List();

    for (var y = 0; y < rawH; y++) {
      for (var x = 0; x < rawW; x++) {
        final offset = (y * rawW + x) * 4;
        final r = pixels[offset];
        final g = pixels[offset + 1];
        final b = pixels[offset + 2];
        final a = pixels[offset + 3];

        // 透明底按白色处理，确保白底黑字干净
        final luminance =
            a < 128 ? 255.0 : (0.299 * r + 0.587 * g + 0.114 * b);
        final isBlack = luminance < threshold;

        // TSPL BITMAP 默认 0=黑 1=白；CPCL CG 默认 1=黑 0=白
        final setBit = invertBits ? isBlack : !isBlack;
        if (setBit) {
          final byteIdx = y * bytesPerRow + (x >> 3);
          out[byteIdx] |= (0x80 >> (x & 7));
        }
      }
    }

    final heightMm = (rawH * 25.4 / dpi).ceil().clamp(20, 220);
    return MonochromeBitmap(
      widthPx: rawW,
      heightPx: rawH,
      bytesPerRow: bytesPerRow,
      data: out,
      heightMm: heightMm,
    );
  }
}
