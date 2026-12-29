# 服装洗水唛打印（Flutter · 已接入打印驱动管理与番茄打印优先适配）

用于编辑、预览和打印服装竖版长条水洗标签的跨平台手机应用（支持 Android / iOS），界面简体中文、本地离线保存模板与驱动配置（无需账号）。

## 本次升级（第二阶段：可插拔打印驱动 + 番茄打印）

- **默认启用「番茄打印驱动」**：
  - 自动从屏幕外纯白底黑字画布导出 **203 / 300 DPI 高清 PNG 标签图**（无标尺、无阴影、零乱码、ISO 3758 矢量图标清晰锐利）；
  - 点击底部「**用番茄打印**」即可调起系统分享菜单，一键发送到「番茄打印 / 番茄标签」App 完成打印；
  - 参数设置内预留 **开放平台 AppKey / 云打印机设备 SN** 配置项，后续如需企业静默云打印可直接填写对接。
- **保留「安装 / 管理驱动」中心**（点击顶部绿色「番茄打印」徽标或插件图标进入）：
  - **番茄打印驱动**（默认安装并主用）
  - **通用 TSPL 标签机驱动**（内置 `SIZE / GAP / DENSITY / BITMAP / PRINT` 真实编码器 + **WiFi / 局域网 TCP 9100 真实 Socket 发送与连通测试**，兼容快麦、佳博、芯烨、汉印、TSC 等）
  - **通用 CPCL 便携蓝牙驱动**（内置 `CG / PRINT` 图形指令编码器，预留蓝牙配对）
  - **高清图片导出 / 系统打印**（300 DPI PNG 系统分享 / AirPrint）
  - **「安装 / 导入驱动」**：支持手动新增机型配置，或直接粘贴导入 JSON 驱动配置包，方便日后扩展新打印机。

> **技术边界说明**：Android / iOS 应用商店包不支持运行时热加载第三方原生 `.so`/`.framework` 二进制驱动；此处「安装驱动」为**本地协议驱动配置包 + 内置指令编码器 + 番茄打印 App 调用通道**。若后续更换为需要专属蓝牙 SDK 的实体机，告知具体品牌型号后可直接按 `PrintDispatcher` 协议扩展适配器。

## 目录结构

```text
care_label_printer/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── care_options.dart           # 洗护类别、面料材质、产地、宽度规格
│   │   ├── care_label_data.dart        # 标签数据、校验与模板 JSON 序列化
│   │   └── printer_driver.dart         # 打印驱动模型与内置驱动目录（番茄打印默认启用）
│   ├── data/
│   │   └── label_catalog.dart          # 13种面料、8种产地、23种 ISO 3758 洗护选项
│   ├── services/
│   │   ├── template_storage.dart       # 模板与草稿本地存储
│   │   ├── driver_storage.dart         # 驱动安装状态、默认驱动与参数持久化
│   │   ├── label_raster_service.dart   # RepaintBoundary 高清 PNG 与 1-bit 黑白位图导出
│   │   ├── print_command_encoder.dart  # TSPL / CPCL 完整指令编码器
│   │   └── print_dispatcher.dart       # 统一打印调度（番茄打印分享 / WiFi TCP 9100）
│   ├── widgets/
│   │   ├── care_symbol_painter.dart    # ISO 3758 矢量洗护图标（CustomPainter）
│   │   ├── label_preview_card.dart     # 30/40/50mm 预览卡片（支持纯白底打印模式）
│   │   ├── fabric_selector.dart        # 多选面料与 100% 校验
│   │   ├── care_category_picker.dart   # 5类洗护可视化点选
│   │   ├── template_sheet.dart         # 本地模板管理面板
│   │   └── driver_manager_sheet.dart   # 打印驱动安装、卸载、切换、参数设置与 JSON 导入
│   └── screens/
│       └── home_screen.dart            # 主界面（含隐藏打印画布与底栏「用番茄打印」）
├── test/
│   └── label_logic_test.dart           # 标签文案、校验、驱动与 TSPL/CPCL 编码测试
└── preview/
    └── index.html                      # 1:1 交互预览（含驱动管理中心与 PNG 导出体验）
```

## 运行方法

### 方式一：本地浏览器直接体验（含驱动管理与 PNG 导出）
```bash
open /Users/siu/.gemini/antigravity/scratch/care_label_printer/preview/index.html
```

### 方式二：运行 Flutter 手机 App（Android / iOS）
```bash
cd /Users/siu/.gemini/antigravity/scratch/care_label_printer
flutter create .
flutter pub get
flutter test
flutter run -d android   # 或 ios / chrome
```
> **iOS 分享说明**：`share_plus` 在 iPad 上弹出分享菜单需要锚点，手机端（iPhone / Android）可直接使用。
