/// 洗护要求的五大类别（对应 ISO 3758 国际洗护标志顺序）
enum CareCategory {
  washing('washing', '洗涤'),
  bleaching('bleaching', '漂白'),
  drying('drying', '干燥'),
  ironing('ironing', '熨烫'),
  dryCleaning('dryCleaning', '干洗');

  const CareCategory(this.id, this.labelZh);
  final String id;
  final String labelZh;
}

/// 单个洗护选项
class CareOption {
  const CareOption({
    required this.id,
    required this.category,
    required this.labelZh,
    required this.labelEn,
    required this.shortZh,
  });

  final String id;
  final CareCategory category;
  final String labelZh;
  final String labelEn;

  /// 选择按钮上使用的简短标签，保持工厂工人易读
  final String shortZh;
}

/// 面料材质选项
class FabricMaterial {
  const FabricMaterial({
    required this.id,
    required this.displayNameZh,
    required this.labelNameZh,
    required this.nameEn,
  });

  final String id;

  /// 选择库显示的完整中文名，如「锦纶（尼龙）」
  final String displayNameZh;

  /// 标签上打印的中文名，如「锦纶」
  final String labelNameZh;

  /// 标签上打印的英文名，如「nylon」
  final String nameEn;
}

/// 产地选项
class OriginOption {
  const OriginOption({
    required this.id,
    required this.labelZh,
    required this.labelEn,
  });

  final String id;
  final String labelZh;
  final String labelEn;

  String get displayText => '$labelZh / $labelEn';
}

/// 标签宽度规格（毫米）
enum LabelWidth {
  w30(30, '30mm'),
  w40(40, '40mm'),
  w50(50, '50mm');

  const LabelWidth(this.mm, this.label);
  final int mm;
  final String label;

  static LabelWidth fromMm(int? mm) {
    return LabelWidth.values.firstWhere(
      (e) => e.mm == mm,
      orElse: () => LabelWidth.w40,
    );
  }
}
