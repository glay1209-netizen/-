import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/care_label_data.dart';
import '../models/printer_driver.dart';
import 'label_raster_service.dart';
import 'print_command_encoder.dart';

/// 打印执行结果
class PrintDispatchResult {
  const PrintDispatchResult({
    required this.success,
    required this.message,
    this.savedFilePath,
  });

  final bool success;
  final String message;
  final String? savedFilePath;
}

/// 统一打印调度器：根据当前已安装并启用的驱动分发打印任务
class PrintDispatcher {
  PrintDispatcher._();

  /// 测试 WiFi / 局域网标签机 TCP 端口连通性（如 192.168.1.100:9100）
  static Future<PrintDispatchResult> testWifiConnection({
    required String host,
    required int port,
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final trimmed = host.trim();
    if (trimmed.isEmpty) {
      return const PrintDispatchResult(
        success: false,
        message: '请先填写打印机 IP 地址（如 192.168.1.100）',
      );
    }
    Socket? socket;
    try {
      socket = await Socket.connect(trimmed, port, timeout: timeout);
      return PrintDispatchResult(
        success: true,
        message: '连接成功：$trimmed:$port 可正常通信',
      );
    } catch (e) {
      return PrintDispatchResult(
        success: false,
        message: '无法连接 $trimmed:$port，请检查手机和打印机是否在同一局域网（$e）',
      );
    } finally {
      await socket?.close();
    }
  }

  /// 执行打印或导出到「番茄打印」App
  static Future<PrintDispatchResult> dispatch({
    required PrinterDriverProfile driver,
    required CareLabelData data,
    required GlobalKey printBoundaryKey,
  }) async {
    switch (driver.protocol) {
      case DriverProtocol.fanqieShare:
      case DriverProtocol.systemShare:
        return _exportAndShare(
          driver: driver,
          data: data,
          boundaryKey: printBoundaryKey,
        );

      case DriverProtocol.tspl:
        if (driver.connectionType == PrinterConnectionType.wifiTcp) {
          return _sendTsplOverWifi(
            driver: driver,
            data: data,
            boundaryKey: printBoundaryKey,
          );
        }
        return const PrintDispatchResult(
          success: false,
          message: 'TSPL 指令已就绪；蓝牙直连需绑定具体打印机蓝牙插件后再启用，当前可先改用「WiFi 直连」或「番茄打印驱动」。',
        );

      case DriverProtocol.cpcl:
        return const PrintDispatchResult(
          success: false,
          message: 'CPCL 指令编码器已就绪；蓝牙直连需确认具体便携打印机型号与蓝牙权限后再绑定，当前请继续使用「番茄打印驱动」。',
        );
    }
  }

  static Future<PrintDispatchResult> _exportAndShare({
    required PrinterDriverProfile driver,
    required CareLabelData data,
    required GlobalKey boundaryKey,
  }) async {
    final pngBytes = await LabelRasterService.capturePng(
      boundaryKey: boundaryKey,
      targetWidthMm: data.labelWidth.mm,
      dpi: driver.dpi,
    );

    final dir = await getTemporaryDirectory();
    final safeStyle = data.styleCode
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final fileName =
        'care_label_${safeStyle.isEmpty ? "item" : safeStyle}_${data.labelWidth.mm}mm_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(pngBytes, flush: true);

    final tip = driver.protocol == DriverProtocol.fanqieShare
        ? '请在分享菜单选择「番茄打印 / 番茄标签」，设置份数 ${data.printCopies} 份即可打印。'
        : '洗水唛高清图（${data.labelWidth.label} · ${driver.dpi}DPI）';

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'image/png')],
      text: tip,
      subject: '${data.brand} ${data.styleCode}',
    );

    return PrintDispatchResult(
      success: true,
      message: driver.protocol == DriverProtocol.fanqieShare
          ? '已生成 ${driver.dpi}DPI 高清标签图并打开分享面板，请选择「番茄打印」完成打印（${data.printCopies} 份）'
          : '已生成高清标签图并打开系统分享/打印面板',
      savedFilePath: file.path,
    );
  }

  static Future<PrintDispatchResult> _sendTsplOverWifi({
    required PrinterDriverProfile driver,
    required CareLabelData data,
    required GlobalKey boundaryKey,
  }) async {
    final host = driver.host.trim();
    if (host.isEmpty) {
      return const PrintDispatchResult(
        success: false,
        message: '请先在「打印驱动」中填写 WiFi 打印机 IP 地址',
      );
    }

    final bitmap = await LabelRasterService.captureMonochrome(
      boundaryKey: boundaryKey,
      targetWidthMm: data.labelWidth.mm,
      dpi: driver.dpi,
      invertBits: false, // TSPL: 0=黑, 1=白
    );

    final payload = PrintCommandEncoder.encodeTspl(
      bitmap: bitmap,
      driver: driver,
      widthMm: data.labelWidth.mm,
      copies: data.printCopies,
    );

    Socket? socket;
    try {
      socket = await Socket.connect(
        host,
        driver.port,
        timeout: const Duration(seconds: 5),
      );
      socket.add(payload);
      await socket.flush();
      return PrintDispatchResult(
        success: true,
        message:
            '已向 $host:${driver.port} 发送 TSPL 打印指令（${data.labelWidth.label}，${data.printCopies} 份）',
      );
    } catch (e) {
      return PrintDispatchResult(
        success: false,
        message: '发送失败：$e',
      );
    } finally {
      await socket?.close();
    }
  }
}
