import 'dart:convert';
import 'dart:typed_data';

import '../models/printer_driver.dart';
import 'label_raster_service.dart';

/// 通用打印协议指令编码器（TSPL / CPCL）
class PrintCommandEncoder {
  PrintCommandEncoder._();

  /// 生成 TSPL 完整打印指令字节流（含 1-bit 位图，兼容快麦/佳博/芯烨/汉印/TSC）
  static Uint8List encodeTspl({
    required MonochromeBitmap bitmap,
    required PrinterDriverProfile driver,
    required int widthMm,
    required int copies,
  }) {
    final safeCopies = copies.clamp(1, 9999);
    final header = StringBuffer()
      ..writeln('SIZE $widthMm mm, ${bitmap.heightMm} mm')
      ..writeln('GAP ${driver.gapMm} mm, 0 mm')
      ..writeln('DENSITY ${driver.density.clamp(1, 15)}')
      ..writeln('DIRECTION 1')
      ..writeln('REFERENCE 0,0')
      ..writeln('CLS')
      ..write('BITMAP 0,0,${bitmap.bytesPerRow},${bitmap.heightPx},0,');

    final footer = '\r\nPRINT $safeCopies,1\r\n';
    final builder = BytesBuilder(copy: false)
      ..add(ascii.encode(header.toString()))
      ..add(bitmap.data)
      ..add(ascii.encode(footer));
    return builder.toBytes();
  }

  /// 生成 CPCL 完整打印指令字节流（兼容常见便携式蓝牙标签机）
  static Uint8List encodeCpcl({
    required MonochromeBitmap bitmap,
    required PrinterDriverProfile driver,
    required int copies,
  }) {
    final safeCopies = copies.clamp(1, 9999);
    final header = StringBuffer()
      ..writeln('! 0 ${driver.dpi} ${driver.dpi} ${bitmap.heightPx + 16} $safeCopies')
      ..writeln('PAGE-WIDTH ${bitmap.widthPx}')
      ..write('CG ${bitmap.bytesPerRow} ${bitmap.heightPx} 0 0 ');

    const footer = '\r\nFORM\r\nPRINT\r\n';
    final builder = BytesBuilder(copy: false)
      ..add(ascii.encode(header.toString()))
      ..add(bitmap.data)
      ..add(ascii.encode(footer));
    return builder.toBytes();
  }

  /// 生成可读的指令摘要，方便在驱动管理页核对参数
  static String buildHeaderPreview({
    required PrinterDriverProfile driver,
    required int widthMm,
    required int copies,
    int heightMm = 72,
  }) {
    final widthPx = LabelRasterService.mmToAlignedDots(widthMm, driver.dpi);
    final heightPx = (heightMm * driver.dpi / 25.4).round();
    final bytesPerRow = (widthPx + 7) ~/ 8;
    if (driver.protocol == DriverProtocol.cpcl) {
      return '! 0 ${driver.dpi} ${driver.dpi} ${heightPx + 16} $copies\n'
          'PAGE-WIDTH $widthPx\n'
          'CG $bytesPerRow $heightPx 0 0 <${bytesPerRow * heightPx} bytes>\n'
          'FORM\nPRINT';
    }
    return 'SIZE $widthMm mm, $heightMm mm\n'
        'GAP ${driver.gapMm} mm, 0 mm\n'
        'DENSITY ${driver.density}\n'
        'DIRECTION 1\n'
        'CLS\n'
        'BITMAP 0,0,$bytesPerRow,$heightPx,0,<${bytesPerRow * heightPx} bytes>\n'
        'PRINT $copies,1';
  }
}
