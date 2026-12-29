import 'dart:convert';

/// 打印驱动协议类型
enum DriverProtocol {
  fanqieShare('fanqie_share', '番茄打印（图片/App调用）'),
  tspl('tspl', 'TSPL 标签指令（蓝牙/WiFi）'),
  cpcl('cpcl', 'CPCL 便携指令（蓝牙）'),
  systemShare('system_share', '系统打印 / 导出图片');

  const DriverProtocol(this.id, this.labelZh);
  final String id;
  final String labelZh;

  static DriverProtocol fromId(String? id) {
    return DriverProtocol.values.firstWhere(
      (e) => e.id == id,
      orElse: () => DriverProtocol.fanqieShare,
    );
  }
}

/// 连接方式
enum PrinterConnectionType {
  appHandoff('app_handoff', '调用番茄打印App'),
  wifiTcp('wifi_tcp', 'WiFi / 局域网 (TCP)'),
  bluetooth('bluetooth', '蓝牙直连（待配对）'),
  systemExport('system_export', '系统分享 / 保存相册');

  const PrinterConnectionType(this.id, this.labelZh);
  final String id;
  final String labelZh;

  static PrinterConnectionType fromId(String? id) {
    return PrinterConnectionType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => PrinterConnectionType.appHandoff,
    );
  }
}

/// 打印驱动配置（可内置、可在线/本地JSON导入安装、可卸载与切换）
class PrinterDriverProfile {
  const PrinterDriverProfile({
    required this.id,
    required this.name,
    required this.version,
    required this.vendor,
    required this.description,
    required this.supportedBrands,
    required this.protocol,
    required this.connectionType,
    required this.installed,
    required this.isBuiltIn,
    this.dpi = 203,
    this.gapMm = 2,
    this.density = 10,
    this.host = '',
    this.port = 9100,
    this.fanqieAppKey = '',
    this.fanqieDeviceSn = '',
  });

  final String id;
  final String name;
  final String version;
  final String vendor;
  final String description;
  final String supportedBrands;
  final DriverProtocol protocol;
  final PrinterConnectionType connectionType;
  final bool installed;
  final bool isBuiltIn;

  /// 打印参数（按宽度自动换算点阵像素）
  final int dpi; // 203 / 300
  final int gapMm; // 洗水唛间隙/黑标间距（mm）
  final int density; // 打印浓度 1-15

  /// WiFi / 局域网直连参数
  final String host;
  final int port;

  /// 番茄打印/快麦开放平台企业参数（可选预留）
  final String fanqieAppKey;
  final String fanqieDeviceSn;

  PrinterDriverProfile copyWith({
    String? id,
    String? name,
    String? version,
    String? vendor,
    String? description,
    String? supportedBrands,
    DriverProtocol? protocol,
    PrinterConnectionType? connectionType,
    bool? installed,
    bool? isBuiltIn,
    int? dpi,
    int? gapMm,
    int? density,
    String? host,
    int? port,
    String? fanqieAppKey,
    String? fanqieDeviceSn,
  }) {
    return PrinterDriverProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      version: version ?? this.version,
      vendor: vendor ?? this.vendor,
      description: description ?? this.description,
      supportedBrands: supportedBrands ?? this.supportedBrands,
      protocol: protocol ?? this.protocol,
      connectionType: connectionType ?? this.connectionType,
      installed: installed ?? this.installed,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      dpi: dpi ?? this.dpi,
      gapMm: gapMm ?? this.gapMm,
      density: density ?? this.density,
      host: host ?? this.host,
      port: port ?? this.port,
      fanqieAppKey: fanqieAppKey ?? this.fanqieAppKey,
      fanqieDeviceSn: fanqieDeviceSn ?? this.fanqieDeviceSn,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'version': version,
        'vendor': vendor,
        'description': description,
        'supportedBrands': supportedBrands,
        'protocol': protocol.id,
        'connectionType': connectionType.id,
        'installed': installed,
        'isBuiltIn': isBuiltIn,
        'dpi': dpi,
        'gapMm': gapMm,
        'density': density,
        'host': host,
        'port': port,
        'fanqieAppKey': fanqieAppKey,
        'fanqieDeviceSn': fanqieDeviceSn,
      };

  factory PrinterDriverProfile.fromJson(Map<String, dynamic> json) {
    return PrinterDriverProfile(
      id: (json['id'] as String?) ??
          'custom_${DateTime.now().microsecondsSinceEpoch}',
      name: (json['name'] as String?) ?? '自定义驱动',
      version: (json['version'] as String?) ?? '1.0.0',
      vendor: (json['vendor'] as String?) ?? '自定义',
      description: (json['description'] as String?) ?? '手动导入的打印机驱动配置',
      supportedBrands: (json['supportedBrands'] as String?) ?? '通用热敏/热转印标签机',
      protocol: DriverProtocol.fromId(json['protocol'] as String?),
      connectionType:
          PrinterConnectionType.fromId(json['connectionType'] as String?),
      installed: (json['installed'] as bool?) ?? true,
      isBuiltIn: (json['isBuiltIn'] as bool?) ?? false,
      dpi: ((json['dpi'] as num?)?.toInt() ?? 203).clamp(150, 600),
      gapMm: ((json['gapMm'] as num?)?.toInt() ?? 2).clamp(0, 20),
      density: ((json['density'] as num?)?.toInt() ?? 10).clamp(1, 15),
      host: (json['host'] as String?) ?? '',
      port: ((json['port'] as num?)?.toInt() ?? 9100).clamp(1, 65535),
      fanqieAppKey: (json['fanqieAppKey'] as String?) ?? '',
      fanqieDeviceSn: (json['fanqieDeviceSn'] as String?) ?? '',
    );
  }

  static String encodeList(List<PrinterDriverProfile> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<PrinterDriverProfile> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(PrinterDriverProfile.fromJson)
        .toList();
  }

  /// 内置驱动包列表（默认安装并启用「番茄打印」）
  static List<PrinterDriverProfile> defaultCatalog() => const [
        PrinterDriverProfile(
          id: 'fanqie_default',
          name: '番茄打印驱动',
          version: '1.1.0',
          vendor: '番茄标签 / 快麦生态',
          description: '当前默认主用。生成高清黑白标签图并直接分享调用「番茄打印」App，零乱码；同时预留开放平台 AppKey / 设备SN 配置。',
          supportedBrands: '兼容番茄打印已适配的快麦、汉印、佳博、芯烨、得力、启锐等',
          protocol: DriverProtocol.fanqieShare,
          connectionType: PrinterConnectionType.appHandoff,
          installed: true,
          isBuiltIn: true,
          dpi: 203,
          gapMm: 2,
          density: 10,
        ),
        PrinterDriverProfile(
          id: 'tspl_wifi_generic',
          name: '通用 TSPL 标签机驱动',
          version: '1.0.0',
          vendor: '通用热敏 / 热转印协议',
          description: '把竖版洗水唛转为 1-bit 黑白光栅位图，直接生成 TSPL 指令（SIZE / GAP / BITMAP / PRINT），支持 WiFi 局域网 9100 端口直连。',
          supportedBrands: '快麦、TSC、佳博 Gprinter、芯烨 Xprinter、汉印 HPRT、科诚等',
          protocol: DriverProtocol.tspl,
          connectionType: PrinterConnectionType.wifiTcp,
          installed: false,
          isBuiltIn: true,
          dpi: 203,
          gapMm: 2,
          density: 11,
          host: '192.168.1.100',
          port: 9100,
        ),
        PrinterDriverProfile(
          id: 'cpcl_bt_generic',
          name: '通用 CPCL 便携蓝牙驱动',
          version: '1.0.0',
          vendor: '通用便携标签协议',
          description: '生成便携式蓝牙标签机通用的 CPCL 图形指令（EG/CG + PRINT），适合后续接入蓝牙插件或厂商 SDK 直连打印。',
          supportedBrands: '汉印便携机、佳博移动机、芝柯、启锐便携蓝牙机等',
          protocol: DriverProtocol.cpcl,
          connectionType: PrinterConnectionType.bluetooth,
          installed: false,
          isBuiltIn: true,
          dpi: 203,
          gapMm: 2,
          density: 10,
        ),
        PrinterDriverProfile(
          id: 'system_export_png',
          name: '高清图片导出 / 系统打印',
          version: '1.0.0',
          vendor: 'Android / iOS 系统通道',
          description: '将标签导出为标准黑白 PNG 高清图，支持通过系统分享发送给微信、AirPrint、电脑打印软件或其他第三方标签 App。',
          supportedBrands: '任意支持图片导入的打印软件或系统打印机',
          protocol: DriverProtocol.systemShare,
          connectionType: PrinterConnectionType.systemExport,
          installed: true,
          isBuiltIn: true,
          dpi: 300,
          gapMm: 2,
          density: 10,
        ),
      ];
}
