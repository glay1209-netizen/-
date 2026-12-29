import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/printer_driver.dart';
import '../services/print_command_encoder.dart';
import '../services/print_dispatcher.dart';

/// 打印驱动管理中心底部面板（安装/卸载驱动、切换默认、参数设置、导入自定义驱动）
class DriverManagerSheet extends StatelessWidget {
  const DriverManagerSheet({
    super.key,
    required this.drivers,
    required this.activeDriverId,
    required this.previewWidthMm,
    required this.previewCopies,
    required this.onInstallToggle,
    required this.onSetActive,
    required this.onUpdateDriver,
    required this.onImportDriver,
    required this.onDeleteCustomDriver,
  });

  final List<PrinterDriverProfile> drivers;
  final String activeDriverId;
  final int previewWidthMm;
  final int previewCopies;
  final void Function(PrinterDriverProfile driver, bool install) onInstallToggle;
  final ValueChanged<PrinterDriverProfile> onSetActive;
  final ValueChanged<PrinterDriverProfile> onUpdateDriver;
  final ValueChanged<PrinterDriverProfile> onImportDriver;
  final ValueChanged<PrinterDriverProfile> onDeleteCustomDriver;

  @override
  Widget build(BuildContext context) {
    final active = drivers.firstWhere(
      (d) => d.id == activeDriverId,
      orElse: () => drivers.first,
    );
    final installedCount = drivers.where((d) => d.installed).length;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      '打印驱动管理',
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () async {
                      final imported = await showDialog<PrinterDriverProfile>(
                        context: context,
                        builder: (_) => const _ImportDriverDialog(),
                      );
                      if (imported != null) {
                        onImportDriver(imported);
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1E40AF),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.add_circle_outline, size: 17),
                    label: const Text('安装/导入驱动'),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // 当前主用驱动提示条
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      size: 18,
                      color: Color(0xFF1D4ED8),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '当前默认：${active.name}（已安装 $installedCount 个驱动）\n'
                        '切换其他品牌或新增打印机时，可在此安装/导入对应驱动配置。',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 驱动列表
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: drivers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, index) {
                    final d = drivers[index];
                    final isActive = d.id == activeDriverId && d.installed;
                    return _DriverCard(
                      driver: d,
                      isActive: isActive,
                      canUninstall: installedCount > 1,
                      onInstall: () => onInstallToggle(d, true),
                      onUninstall: () => onInstallToggle(d, false),
                      onSetActive: () => onSetActive(d),
                      onConfigure: () async {
                        final updated = await showDialog<PrinterDriverProfile>(
                          context: ctx,
                          builder: (_) => _ConfigureDriverDialog(
                            driver: d,
                            previewWidthMm: previewWidthMm,
                            previewCopies: previewCopies,
                          ),
                        );
                        if (updated != null) {
                          onUpdateDriver(updated);
                        }
                      },
                      onDeleteCustom: d.isBuiltIn
                          ? null
                          : () => onDeleteCustomDriver(d),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({
    required this.driver,
    required this.isActive,
    required this.canUninstall,
    required this.onInstall,
    required this.onUninstall,
    required this.onSetActive,
    required this.onConfigure,
    this.onDeleteCustom,
  });

  final PrinterDriverProfile driver;
  final bool isActive;
  final bool canUninstall;
  final VoidCallback onInstall;
  final VoidCallback onUninstall;
  final VoidCallback onSetActive;
  final VoidCallback onConfigure;
  final VoidCallback? onDeleteCustom;

  @override
  Widget build(BuildContext context) {
    final badgeColor = isActive
        ? const Color(0xFF059669)
        : driver.installed
            ? const Color(0xFF1D4ED8)
            : const Color(0xFF64748B);
    final badgeBg = isActive
        ? const Color(0xFFECFDF5)
        : driver.installed
            ? const Color(0xFFEFF6FF)
            : const Color(0xFFF1F5F9);
    final badgeText = isActive
        ? '当前主用'
        : driver.installed
            ? '已安装'
            : '未安装';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFF8FAFF) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
          width: isActive ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${driver.name}  v${driver.version}',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${driver.vendor} · ${driver.connectionType.labelZh} · ${driver.dpi} DPI',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            driver.description,
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '兼容：${driver.supportedBrands}',
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (!driver.installed)
                FilledButton.icon(
                  onPressed: onInstall,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1E40AF),
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ),
                  icon: const Icon(Icons.download_outlined, size: 16),
                  label: const Text('安装驱动', style: TextStyle(fontSize: 12.5)),
                )
              else ...[
                if (!isActive)
                  FilledButton.tonal(
                    onPressed: onSetActive,
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                    child: const Text('设为默认', style: TextStyle(fontSize: 12.5)),
                  ),
                OutlinedButton.icon(
                  onPressed: onConfigure,
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  ),
                  icon: const Icon(Icons.tune, size: 15),
                  label: const Text('参数设置', style: TextStyle(fontSize: 12.5)),
                ),
                if (canUninstall && !isActive)
                  TextButton(
                    onPressed: onUninstall,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF64748B),
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('卸载', style: TextStyle(fontSize: 12.5)),
                  ),
              ],
              if (onDeleteCustom != null && !isActive)
                TextButton(
                  onPressed: onDeleteCustom,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('删除', style: TextStyle(fontSize: 12.5)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConfigureDriverDialog extends StatefulWidget {
  const _ConfigureDriverDialog({
    required this.driver,
    required this.previewWidthMm,
    required this.previewCopies,
  });

  final PrinterDriverProfile driver;
  final int previewWidthMm;
  final int previewCopies;

  @override
  State<_ConfigureDriverDialog> createState() => _ConfigureDriverDialogState();
}

class _ConfigureDriverDialogState extends State<_ConfigureDriverDialog> {
  late int _dpi;
  late final TextEditingController _gapCtrl;
  late final TextEditingController _densityCtrl;
  late final TextEditingController _hostCtrl;
  late final TextEditingController _portCtrl;
  late final TextEditingController _appKeyCtrl;
  late final TextEditingController _snCtrl;

  bool _testing = false;
  String? _testResult;
  bool _testOk = false;

  @override
  void initState() {
    super.initState();
    _dpi = widget.driver.dpi;
    _gapCtrl = TextEditingController(text: widget.driver.gapMm.toString());
    _densityCtrl = TextEditingController(text: widget.driver.density.toString());
    _hostCtrl = TextEditingController(text: widget.driver.host);
    _portCtrl = TextEditingController(text: widget.driver.port.toString());
    _appKeyCtrl = TextEditingController(text: widget.driver.fanqieAppKey);
    _snCtrl = TextEditingController(text: widget.driver.fanqieDeviceSn);
  }

  @override
  void dispose() {
    _gapCtrl.dispose();
    _densityCtrl.dispose();
    _hostCtrl.dispose();
    _portCtrl.dispose();
    _appKeyCtrl.dispose();
    _snCtrl.dispose();
    super.dispose();
  }

  PrinterDriverProfile _buildUpdated() {
    return widget.driver.copyWith(
      dpi: _dpi,
      gapMm: (int.tryParse(_gapCtrl.text) ?? widget.driver.gapMm).clamp(0, 20),
      density: (int.tryParse(_densityCtrl.text) ?? widget.driver.density)
          .clamp(1, 15),
      host: _hostCtrl.text.trim(),
      port: (int.tryParse(_portCtrl.text) ?? widget.driver.port)
          .clamp(1, 65535),
      fanqieAppKey: _appKeyCtrl.text.trim(),
      fanqieDeviceSn: _snCtrl.text.trim(),
    );
  }

  Future<void> _testWifi() async {
    setState(() {
      _testing = true;
      _testResult = null;
    });
    final res = await PrintDispatcher.testWifiConnection(
      host: _hostCtrl.text,
      port: int.tryParse(_portCtrl.text) ?? 9100,
    );
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testOk = res.success;
      _testResult = res.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isFanqie = widget.driver.protocol == DriverProtocol.fanqieShare;
    final isWifi = widget.driver.connectionType == PrinterConnectionType.wifiTcp;
    final showCmdPreview = widget.driver.protocol == DriverProtocol.tspl ||
        widget.driver.protocol == DriverProtocol.cpcl;

    return AlertDialog(
      title: Text(
        '${widget.driver.name} 参数设置',
        style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '打印清晰度（DPI）',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 203, label: Text('203 DPI（常规）')),
                ButtonSegment(value: 300, label: Text('300 DPI（高清）')),
              ],
              selected: {_dpi},
              onSelectionChanged: (s) => setState(() => _dpi = s.first),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _gapCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      isDense: true,
                      labelText: '标签间距(mm)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _densityCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      isDense: true,
                      labelText: '浓度(1-15)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            if (isWifi) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _hostCtrl,
                      decoration: const InputDecoration(
                        isDense: true,
                        labelText: '打印机 IP 地址',
                        hintText: '192.168.1.100',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: TextField(
                      controller: _portCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        isDense: true,
                        labelText: '端口',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _testing ? null : _testWifi,
                icon: _testing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.wifi_find, size: 16),
                label: Text(_testing ? '测试中…' : '测试局域网连接'),
              ),
              if (_testResult != null) ...[
                const SizedBox(height: 6),
                Text(
                  _testResult!,
                  style: TextStyle(
                    fontSize: 12,
                    color: _testOk
                        ? const Color(0xFF059669)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ],
            ],
            if (isFanqie) ...[
              const SizedBox(height: 12),
              const Text(
                '番茄打印开放平台（可选，默认直接分享调用App即可打印）',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _appKeyCtrl,
                decoration: const InputDecoration(
                  isDense: true,
                  labelText: '开放平台 AppKey（选填）',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _snCtrl,
                decoration: const InputDecoration(
                  isDense: true,
                  labelText: '云打印机设备 SN（选填）',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            if (showCmdPreview) ...[
              const SizedBox(height: 12),
              const Text(
                '指令头预览（按当前标签尺寸生成）',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  PrintCommandEncoder.buildHeaderPreview(
                    driver: _buildUpdated(),
                    widthMm: widget.previewWidthMm,
                    copies: widget.previewCopies,
                  ),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10.5,
                    color: Color(0xFFE2E8F0),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_buildUpdated()),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF1E40AF),
          ),
          child: const Text('保存参数'),
        ),
      ],
    );
  }
}

class _ImportDriverDialog extends StatefulWidget {
  const _ImportDriverDialog();

  @override
  State<_ImportDriverDialog> createState() => _ImportDriverDialogState();
}

class _ImportDriverDialogState extends State<_ImportDriverDialog> {
  final _nameCtrl = TextEditingController();
  final _brandsCtrl = TextEditingController();
  final _hostCtrl = TextEditingController();
  final _jsonCtrl = TextEditingController();
  DriverProtocol _protocol = DriverProtocol.tspl;
  bool _useJson = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandsCtrl.dispose();
    _hostCtrl.dispose();
    _jsonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_useJson) {
      try {
        final map = jsonDecode(_jsonCtrl.text.trim()) as Map<String, dynamic>;
        final profile = PrinterDriverProfile.fromJson({
          ...map,
          'installed': true,
          'isBuiltIn': false,
        });
        Navigator.of(context).pop(profile);
      } catch (_) {
        setState(() => _error = 'JSON 格式不正确，请检查后重试');
      }
      return;
    }

    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = '请填写驱动名称（如：快麦 KM-118DW）');
      return;
    }

    final conn = switch (_protocol) {
      DriverProtocol.fanqieShare => PrinterConnectionType.appHandoff,
      DriverProtocol.tspl => PrinterConnectionType.wifiTcp,
      DriverProtocol.cpcl => PrinterConnectionType.bluetooth,
      DriverProtocol.systemShare => PrinterConnectionType.systemExport,
    };

    Navigator.of(context).pop(
      PrinterDriverProfile(
        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        version: '1.0.0',
        vendor: '自定义安装',
        description: '用户手动安装的打印机驱动配置。',
        supportedBrands: _brandsCtrl.text.trim().isEmpty
            ? name
            : _brandsCtrl.text.trim(),
        protocol: _protocol,
        connectionType: conn,
        installed: true,
        isBuiltIn: false,
        host: _hostCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        '安装 / 导入新驱动',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('手动添加')),
                ButtonSegment(value: true, label: Text('导入 JSON')),
              ],
              selected: {_useJson},
              onSelectionChanged: (s) => setState(() {
                _useJson = s.first;
                _error = null;
              }),
            ),
            const SizedBox(height: 12),
            if (!_useJson) ...[
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  isDense: true,
                  labelText: '驱动名称 *',
                  hintText: '如：佳博 GP-3120TU 洗水唛',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<DriverProtocol>(
                value: _protocol,
                isExpanded: true,
                decoration: const InputDecoration(
                  isDense: true,
                  labelText: '打印协议',
                  border: OutlineInputBorder(),
                ),
                items: DriverProtocol.values
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(p.labelZh),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _protocol = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _brandsCtrl,
                decoration: const InputDecoration(
                  isDense: true,
                  labelText: '适用型号（选填）',
                  hintText: '如：快麦 / 汉印 / 芯烨',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_protocol == DriverProtocol.tspl) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _hostCtrl,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'WiFi 打印机 IP（选填）',
                    hintText: '192.168.1.100',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ] else ...[
              const Text(
                '粘贴驱动配置 JSON（后续可直接下发新机型配置文件）：',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _jsonCtrl,
                maxLines: 6,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
                decoration: const InputDecoration(
                  hintText:
                      '{\n  "name": "快麦 KM-118DW",\n  "protocol": "tspl",\n  "dpi": 300,\n  "gapMm": 2,\n  "host": "192.168.1.108",\n  "port": 9100\n}',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF1E40AF),
          ),
          child: const Text('确认安装'),
        ),
      ],
    );
  }
}
