import 'package:shared_preferences/shared_preferences.dart';

import '../models/care_label_data.dart';

/// 本地存储服务（离线使用，无需联网和账号）
class TemplateStorage {
  TemplateStorage._();

  static const String _templatesKey = 'care_label_templates_v1';
  static const String _lastDraftKey = 'care_label_last_draft_v1';

  static Future<List<LabelTemplate>> loadTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_templatesKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final list = LabelTemplate.decodeList(raw);
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveTemplates(List<LabelTemplate> templates) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_templatesKey, LabelTemplate.encodeList(templates));
  }

  /// 保存当前编辑草稿，方便下次打开App继续编辑
  static Future<void> saveDraft(CareLabelData data) async {
    final prefs = await SharedPreferences.getInstance();
    final temp = LabelTemplate(
      id: '__draft__',
      name: '__draft__',
      updatedAt: DateTime.now(),
      data: data,
    );
    await prefs.setString(_lastDraftKey, LabelTemplate.encodeList([temp]));
  }

  static Future<CareLabelData?> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastDraftKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = LabelTemplate.decodeList(raw);
      if (list.isEmpty) return null;
      return list.first.data;
    } catch (_) {
      return null;
    }
  }
}

/// 阶段二打印机连接预留接口（第一阶段不做具体实现，不假设任何品牌/协议）
abstract class LabelPrinterService {
  Future<void> printLabel({
    required CareLabelData data,
    required int copies,
  });
}
