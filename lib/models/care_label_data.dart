import 'dart:convert';

import 'care_options.dart';
import '../data/label_catalog.dart';

/// 已选中的一条面料成分记录
class FabricEntry {
  const FabricEntry({
    required this.materialId,
    required this.percentage,
    this.customZh = '',
    this.customEn = '',
  });

  final String materialId;
  final int percentage;
  final String customZh;
  final String customEn;

  FabricMaterial get material => LabelCatalog.findMaterial(materialId);

  String get displayZh {
    if (materialId == 'other' && customZh.trim().isNotEmpty) {
      return customZh.trim();
    }
    return material.labelNameZh;
  }

  String get displayEn {
    if (materialId == 'other' && customEn.trim().isNotEmpty) {
      return customEn.trim();
    }
    return material.nameEn;
  }

  FabricEntry copyWith({
    String? materialId,
    int? percentage,
    String? customZh,
    String? customEn,
  }) {
    return FabricEntry(
      materialId: materialId ?? this.materialId,
      percentage: percentage ?? this.percentage,
      customZh: customZh ?? this.customZh,
      customEn: customEn ?? this.customEn,
    );
  }

  Map<String, dynamic> toJson() => {
        'materialId': materialId,
        'percentage': percentage,
        'customZh': customZh,
        'customEn': customEn,
      };

  factory FabricEntry.fromJson(Map<String, dynamic> json) => FabricEntry(
        materialId: (json['materialId'] as String?) ?? 'cotton',
        percentage: (json['percentage'] as num?)?.toInt() ?? 0,
        customZh: (json['customZh'] as String?) ?? '',
        customEn: (json['customEn'] as String?) ?? '',
      );
}

/// 洗水标签完整配置数据
class CareLabelData {
  const CareLabelData({
    required this.brand,
    required this.styleCode,
    required this.originId,
    required this.customOriginZh,
    required this.customOriginEn,
    required this.qcCode,
    required this.fabrics,
    required this.selectedCareIds,
    required this.labelWidth,
    required this.printCopies,
  });

  final String brand;
  final String styleCode;

  /// 当 originId == 'custom' 时使用 customOriginZh / customOriginEn
  final String originId;
  final String customOriginZh;
  final String customOriginEn;

  final String qcCode;
  final List<FabricEntry> fabrics;

  /// 5个洗护类别对应的选中 option.id
  final Map<CareCategory, String> selectedCareIds;

  final LabelWidth labelWidth;
  final int printCopies;

  /// 默认初始化标签（与需求验收样例完全一致）
  factory CareLabelData.defaults() {
    return const CareLabelData(
      brand: 'Hansey',
      styleCode: 'HS-W26C466AE',
      originId: 'cn',
      customOriginZh: '',
      customOriginEn: '',
      qcCode: '01',
      fabrics: [
        FabricEntry(materialId: 'cotton', percentage: 100),
      ],
      selectedCareIds: {
        CareCategory.washing: 'wash_40',
        CareCategory.bleaching: 'bleach_no',
        CareCategory.drying: 'dry_line',
        CareCategory.ironing: 'iron_150',
        CareCategory.dryCleaning: 'dryclean_no',
      },
      labelWidth: LabelWidth.w40,
      printCopies: 1,
    );
  }

  /// 当前面料百分比总和
  int get totalPercentage =>
      fabrics.fold(0, (sum, item) => sum + item.percentage);

  /// 校验面料成分是否有效（至少选一项且总和严格等于 100%）
  bool get isFabricValid => fabrics.isNotEmpty && totalPercentage == 100;

  /// 校验错误提示文案，无错误返回 null
  String? get fabricValidationMessage {
    if (fabrics.isEmpty) {
      return '请至少选择一种面料成分';
    }
    final total = totalPercentage;
    if (total < 100) {
      return '当前总和为 $total%，必须等于 100%（还差 ${100 - total}%）';
    }
    if (total > 100) {
      return '当前总和为 $total%，必须等于 100%（超出 ${total - 100}%）';
    }
    return null;
  }

  /// 标签中文面料行，例如「面料 100%棉」或「面料 95%棉 5%氨纶」
  String get fabricLineZh {
    if (fabrics.isEmpty) return '面料 --';
    final parts = fabrics.map((e) => '${e.percentage}%${e.displayZh}').join(' ');
    return '面料 $parts';
  }

  /// 标签英文面料行，例如「Fabric 100% cotton」或「Fabric 95% cotton 5% elastane」
  String get fabricLineEn {
    if (fabrics.isEmpty) return 'Fabric --';
    final parts = fabrics.map((e) => '${e.percentage}% ${e.displayEn}').join(' ');
    return 'Fabric $parts';
  }

  /// 产地中文
  String get originZh {
    if (originId == 'custom') {
      final text = customOriginZh.trim();
      return text.isEmpty ? '中国制造' : text;
    }
    return LabelCatalog.findOrigin(originId).labelZh;
  }

  /// 产地英文
  String get originEn {
    if (originId == 'custom') {
      final text = customOriginEn.trim();
      return text.isEmpty ? 'Made in China' : text;
    }
    return LabelCatalog.findOrigin(originId).labelEn;
  }

  /// 产地完整中英文
  String get originLine => '$originZh / $originEn';

  /// 质检显示文案
  String get qcLine {
    final code = qcCode.trim().isEmpty ? '--' : qcCode.trim();
    return '质检：$code / QC:$code';
  }

  /// 按国际标准顺序返回5个选中的洗护选项
  List<CareOption> get selectedCareOptions {
    return CareCategory.values.map((category) {
      final id = selectedCareIds[category];
      return LabelCatalog.findCareOption(category, id);
    }).toList();
  }

  CareLabelData copyWith({
    String? brand,
    String? styleCode,
    String? originId,
    String? customOriginZh,
    String? customOriginEn,
    String? qcCode,
    List<FabricEntry>? fabrics,
    Map<CareCategory, String>? selectedCareIds,
    LabelWidth? labelWidth,
    int? printCopies,
  }) {
    return CareLabelData(
      brand: brand ?? this.brand,
      styleCode: styleCode ?? this.styleCode,
      originId: originId ?? this.originId,
      customOriginZh: customOriginZh ?? this.customOriginZh,
      customOriginEn: customOriginEn ?? this.customOriginEn,
      qcCode: qcCode ?? this.qcCode,
      fabrics: fabrics ?? this.fabrics,
      selectedCareIds: selectedCareIds ?? this.selectedCareIds,
      labelWidth: labelWidth ?? this.labelWidth,
      printCopies: printCopies ?? this.printCopies,
    );
  }

  Map<String, dynamic> toJson() => {
        'brand': brand,
        'styleCode': styleCode,
        'originId': originId,
        'customOriginZh': customOriginZh,
        'customOriginEn': customOriginEn,
        'qcCode': qcCode,
        'fabrics': fabrics.map((e) => e.toJson()).toList(),
        'selectedCareIds': {
          for (final entry in selectedCareIds.entries) entry.key.id: entry.value,
        },
        'labelWidthMm': labelWidth.mm,
        'printCopies': printCopies,
      };

  factory CareLabelData.fromJson(Map<String, dynamic> json) {
    final defaults = CareLabelData.defaults();
    final rawCare = (json['selectedCareIds'] as Map<String, dynamic>?) ?? {};
    final parsedCare = <CareCategory, String>{};
    for (final cat in CareCategory.values) {
      parsedCare[cat] =
          (rawCare[cat.id] as String?) ?? defaults.selectedCareIds[cat]!;
    }

    final rawFabrics = json['fabrics'] as List<dynamic>?;
    final parsedFabrics = rawFabrics != null
        ? rawFabrics
            .whereType<Map<String, dynamic>>()
            .map(FabricEntry.fromJson)
            .toList()
        : defaults.fabrics;

    return CareLabelData(
      brand: (json['brand'] as String?) ?? defaults.brand,
      styleCode: (json['styleCode'] as String?) ?? defaults.styleCode,
      originId: (json['originId'] as String?) ?? defaults.originId,
      customOriginZh: (json['customOriginZh'] as String?) ?? '',
      customOriginEn: (json['customOriginEn'] as String?) ?? '',
      qcCode: (json['qcCode'] as String?) ?? defaults.qcCode,
      fabrics: parsedFabrics,
      selectedCareIds: parsedCare,
      labelWidth: LabelWidth.fromMm((json['labelWidthMm'] as num?)?.toInt()),
      printCopies: ((json['printCopies'] as num?)?.toInt() ?? 1).clamp(1, 9999),
    );
  }
}

/// 本地保存的标签模板
class LabelTemplate {
  const LabelTemplate({
    required this.id,
    required this.name,
    required this.updatedAt,
    required this.data,
  });

  final String id;
  final String name;
  final DateTime updatedAt;
  final CareLabelData data;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'updatedAt': updatedAt.toIso8601String(),
        'data': data.toJson(),
      };

  factory LabelTemplate.fromJson(Map<String, dynamic> json) => LabelTemplate(
        id: (json['id'] as String?) ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: (json['name'] as String?) ?? '未命名模板',
        updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
            DateTime.now(),
        data: CareLabelData.fromJson(
          (json['data'] as Map<String, dynamic>?) ?? {},
        ),
      );

  static String encodeList(List<LabelTemplate> templates) {
    return jsonEncode(templates.map((e) => e.toJson()).toList());
  }

  static List<LabelTemplate> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(LabelTemplate.fromJson)
        .toList();
  }
}
