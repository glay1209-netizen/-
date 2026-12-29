import 'package:shared_preferences/shared_preferences.dart';

import '../models/printer_driver.dart';

/// 打印驱动本地管理器（安装/卸载、切换默认驱动、导入自定义JSON驱动、保存连接参数）
class DriverStorage {
  DriverStorage._();

  static const String _driversKey = 'care_label_drivers_v1';
  static const String _activeDriverIdKey = 'care_label_active_driver_id_v1';

  static Future<List<PrinterDriverProfile>> loadDrivers() async {
    final prefs = await SharedPreferences.getInstance();
    final defaults = PrinterDriverProfile.defaultCatalog();
    final raw = prefs.getString(_driversKey);
    if (raw == null || raw.isEmpty) {
      return defaults;
    }
    try {
      final saved = PrinterDriverProfile.decodeList(raw);
      final savedById = {for (final d in saved) d.id: d};
      final merged = <PrinterDriverProfile>[];

      // 保留内置驱动的最新描述，同时保留用户的安装状态与连接参数
      for (final def in defaults) {
        final existing = savedById.remove(def.id);
        if (existing != null) {
          merged.add(def.copyWith(
            installed: existing.installed,
            dpi: existing.dpi,
            gapMm: existing.gapMm,
            density: existing.density,
            host: existing.host,
            port: existing.port,
            fanqieAppKey: existing.fanqieAppKey,
            fanqieDeviceSn: existing.fanqieDeviceSn,
          ));
        } else {
          merged.add(def);
        }
      }

      // 追加用户手动导入的自定义驱动
      merged.addAll(savedById.values);
      return merged;
    } catch (_) {
      return defaults;
    }
  }

  static Future<void> saveDrivers(List<PrinterDriverProfile> drivers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _driversKey,
      PrinterDriverProfile.encodeList(drivers),
    );
  }

  static Future<String> loadActiveDriverId(
    List<PrinterDriverProfile> drivers,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_activeDriverIdKey);
    if (saved != null &&
        drivers.any((d) => d.id == saved && d.installed)) {
      return saved;
    }
    final fanqie = drivers.where(
      (d) => d.id == 'fanqie_default' && d.installed,
    );
    if (fanqie.isNotEmpty) return fanqie.first.id;

    final firstInstalled = drivers.where((d) => d.installed);
    if (firstInstalled.isNotEmpty) return firstInstalled.first.id;
    return drivers.first.id;
  }

  static Future<void> saveActiveDriverId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeDriverIdKey, id);
  }
}
