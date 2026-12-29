import '../models/care_options.dart';

/// 服装洗水唛内置选项库（面料、产地、ISO 3758 洗护要求）
class LabelCatalog {
  LabelCatalog._();

  static const String customOriginId = 'custom';

  /// 产地选项库
  static const List<OriginOption> origins = [
    OriginOption(id: 'cn', labelZh: '中国制造', labelEn: 'Made in China'),
    OriginOption(id: 'vn', labelZh: '越南制造', labelEn: 'Made in Vietnam'),
    OriginOption(id: 'bd', labelZh: '孟加拉制造', labelEn: 'Made in Bangladesh'),
    OriginOption(id: 'kh', labelZh: '柬埔寨制造', labelEn: 'Made in Cambodia'),
    OriginOption(id: 'in', labelZh: '印度制造', labelEn: 'Made in India'),
    OriginOption(id: 'tr', labelZh: '土耳其制造', labelEn: 'Made in Turkey'),
    OriginOption(id: 'id', labelZh: '印度尼西亚制造', labelEn: 'Made in Indonesia'),
    OriginOption(id: 'pk', labelZh: '巴基斯坦制造', labelEn: 'Made in Pakistan'),
  ];

  /// 13种面料材质选项库（严格按要求的中英文对照）
  static const List<FabricMaterial> materials = [
    FabricMaterial(
      id: 'cotton',
      displayNameZh: '棉',
      labelNameZh: '棉',
      nameEn: 'cotton',
    ),
    FabricMaterial(
      id: 'polyester',
      displayNameZh: '涤纶',
      labelNameZh: '涤纶',
      nameEn: 'polyester',
    ),
    FabricMaterial(
      id: 'nylon',
      displayNameZh: '锦纶（尼龙）',
      labelNameZh: '锦纶',
      nameEn: 'nylon',
    ),
    FabricMaterial(
      id: 'elastane',
      displayNameZh: '氨纶',
      labelNameZh: '氨纶',
      nameEn: 'elastane',
    ),
    FabricMaterial(
      id: 'wool',
      displayNameZh: '羊毛',
      labelNameZh: '羊毛',
      nameEn: 'wool',
    ),
    FabricMaterial(
      id: 'silk',
      displayNameZh: '真丝',
      labelNameZh: '真丝',
      nameEn: 'silk',
    ),
    FabricMaterial(
      id: 'linen',
      displayNameZh: '亚麻',
      labelNameZh: '亚麻',
      nameEn: 'linen',
    ),
    FabricMaterial(
      id: 'viscose',
      displayNameZh: '粘纤',
      labelNameZh: '粘纤',
      nameEn: 'viscose',
    ),
    FabricMaterial(
      id: 'acrylic',
      displayNameZh: '腈纶',
      labelNameZh: '腈纶',
      nameEn: 'acrylic',
    ),
    FabricMaterial(
      id: 'modal',
      displayNameZh: '莫代尔',
      labelNameZh: '莫代尔',
      nameEn: 'modal',
    ),
    FabricMaterial(
      id: 'tencel',
      displayNameZh: '天丝',
      labelNameZh: '天丝',
      nameEn: 'tencel',
    ),
    FabricMaterial(
      id: 'leather',
      displayNameZh: '皮革',
      labelNameZh: '皮革',
      nameEn: 'leather',
    ),
    FabricMaterial(
      id: 'other',
      displayNameZh: '其他',
      labelNameZh: '其他',
      nameEn: 'other',
    ),
  ];

  /// 5大类洗护要求选项库（对应 ISO 3758 国际洗护符号）
  static const Map<CareCategory, List<CareOption>> careOptions = {
    CareCategory.washing: [
      CareOption(
        id: 'wash_30',
        category: CareCategory.washing,
        shortZh: '最高30℃',
        labelZh: '最高洗涤温度30℃',
        labelEn: 'maximum washing temperature 30°C',
      ),
      CareOption(
        id: 'wash_40',
        category: CareCategory.washing,
        shortZh: '最高40℃',
        labelZh: '最高洗涤温度40℃',
        labelEn: 'maximum washing temperature 40°C',
      ),
      CareOption(
        id: 'wash_50',
        category: CareCategory.washing,
        shortZh: '最高50℃',
        labelZh: '最高洗涤温度50℃',
        labelEn: 'maximum washing temperature 50°C',
      ),
      CareOption(
        id: 'wash_60',
        category: CareCategory.washing,
        shortZh: '最高60℃',
        labelZh: '最高洗涤温度60℃',
        labelEn: 'maximum washing temperature 60°C',
      ),
      CareOption(
        id: 'wash_hand',
        category: CareCategory.washing,
        shortZh: '手洗',
        labelZh: '手洗',
        labelEn: 'hand wash',
      ),
      CareOption(
        id: 'wash_no',
        category: CareCategory.washing,
        shortZh: '不可水洗',
        labelZh: '不可水洗',
        labelEn: 'do not wash',
      ),
    ],
    CareCategory.bleaching: [
      CareOption(
        id: 'bleach_no',
        category: CareCategory.bleaching,
        shortZh: '不可漂白',
        labelZh: '不可漂白',
        labelEn: 'do not bleach',
      ),
      CareOption(
        id: 'bleach_oxygen',
        category: CareCategory.bleaching,
        shortZh: '可用氧漂',
        labelZh: '可用氧漂',
        labelEn: 'only oxygen bleach allowed',
      ),
      CareOption(
        id: 'bleach_chlorine',
        category: CareCategory.bleaching,
        shortZh: '可用氯漂',
        labelZh: '可用氯漂',
        labelEn: 'any bleach allowed',
      ),
    ],
    CareCategory.drying: [
      CareOption(
        id: 'dry_line',
        category: CareCategory.drying,
        shortZh: '悬挂晾干',
        labelZh: '悬挂晾干',
        labelEn: 'line drying',
      ),
      CareOption(
        id: 'dry_flat',
        category: CareCategory.drying,
        shortZh: '平摊晾干',
        labelZh: '平摊晾干',
        labelEn: 'flat drying',
      ),
      CareOption(
        id: 'dry_shade',
        category: CareCategory.drying,
        shortZh: '阴干',
        labelZh: '阴干',
        labelEn: 'dry in the shade',
      ),
      CareOption(
        id: 'dry_no_wring',
        category: CareCategory.drying,
        shortZh: '不可拧干',
        labelZh: '不可拧干',
        labelEn: 'do not wring',
      ),
      CareOption(
        id: 'dry_tumble_low',
        category: CareCategory.drying,
        shortZh: '滚筒低热',
        labelZh: '滚筒烘干低热',
        labelEn: 'tumble drying low temperature',
      ),
      CareOption(
        id: 'dry_no_tumble',
        category: CareCategory.drying,
        shortZh: '不可滚筒烘干',
        labelZh: '不可滚筒烘干',
        labelEn: 'do not tumble dry',
      ),
    ],
    CareCategory.ironing: [
      CareOption(
        id: 'iron_110',
        category: CareCategory.ironing,
        shortZh: '最高110℃',
        labelZh: '熨斗底板最高温度110℃',
        labelEn: 'iron at maximum sole plate temperature of 110°C',
      ),
      CareOption(
        id: 'iron_150',
        category: CareCategory.ironing,
        shortZh: '最高150℃',
        labelZh: '熨斗底板最高温度150℃',
        labelEn: 'iron at maximum sole plate temperature of 150°C',
      ),
      CareOption(
        id: 'iron_200',
        category: CareCategory.ironing,
        shortZh: '最高200℃',
        labelZh: '熨斗底板最高温度200℃',
        labelEn: 'iron at maximum sole plate temperature of 200°C',
      ),
      CareOption(
        id: 'iron_no',
        category: CareCategory.ironing,
        shortZh: '不可熨烫',
        labelZh: '不可熨烫',
        labelEn: 'do not iron',
      ),
      CareOption(
        id: 'iron_no_steam',
        category: CareCategory.ironing,
        shortZh: '不可蒸汽熨烫',
        labelZh: '不可蒸汽熨烫',
        labelEn: 'do not steam iron',
      ),
    ],
    CareCategory.dryCleaning: [
      CareOption(
        id: 'dryclean_no',
        category: CareCategory.dryCleaning,
        shortZh: '不可干洗',
        labelZh: '不可干洗',
        labelEn: 'do not dry-clean',
      ),
      CareOption(
        id: 'dryclean_normal',
        category: CareCategory.dryCleaning,
        shortZh: '常规干洗',
        labelZh: '常规干洗',
        labelEn: 'professional dry-cleaning',
      ),
      CareOption(
        id: 'dryclean_mild',
        category: CareCategory.dryCleaning,
        shortZh: '温和干洗',
        labelZh: '温和干洗',
        labelEn: 'mild professional dry-cleaning',
      ),
    ],
  };

  static FabricMaterial findMaterial(String id) {
    return materials.firstWhere(
      (e) => e.id == id,
      orElse: () => materials.first,
    );
  }

  static OriginOption findOrigin(String id) {
    return origins.firstWhere(
      (e) => e.id == id,
      orElse: () => origins.first,
    );
  }

  static CareOption findCareOption(CareCategory category, String? id) {
    final options = careOptions[category]!;
    if (id == null) return options.first;
    return options.firstWhere(
      (e) => e.id == id,
      orElse: () => options.first,
    );
  }
}
