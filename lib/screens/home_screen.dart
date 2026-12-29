import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/label_catalog.dart';
import '../models/care_label_data.dart';
import '../models/care_options.dart';
import '../models/printer_driver.dart';
import '../services/driver_storage.dart';
import '../services/print_dispatcher.dart';
import '../services/template_storage.dart';
import '../widgets/care_category_picker.dart';
import '../widgets/driver_manager_sheet.dart';
import '../widgets/fabric_selector.dart';
import '../widgets/label_preview_card.dart';
import '../widgets/template_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CareLabelData _data = CareLabelData.defaults();
  List<LabelTemplate> _templates = [];
  List<PrinterDriverProfile> _drivers = PrinterDriverProfile.defaultCatalog();
  String _activeDriverId = 'fanqie_default';
  bool _printing = false;

  int _activeTab = 0; // 0: 基本信息, 1: 面料成分, 2: 洗护要求
  bool _previewExpanded = true;

  /// 用于导出纯白底黑字无阴影标签位图（番茄打印 PNG / TSPL / CPCL）
  final GlobalKey _printBoundaryKey = GlobalKey();

  late final TextEditingController _brandCtrl;
  late final TextEditingController _styleCtrl;
  late final TextEditingController _qcCtrl;
  late final TextEditingController _originZhCtrl;
  late final TextEditingController _originEnCtrl;
  late final TextEditingController _copiesCtrl;

  PrinterDriverProfile get _activeDriver {
    return _drivers.firstWhere(
      (d) => d.id == _activeDriverId && d.installed,
      orElse: () => _drivers.firstWhere(
        (d) => d.installed,
        orElse: () => _drivers.first,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _brandCtrl = TextEditingController(text: _data.brand);
    _styleCtrl = TextEditingController(text: _data.styleCode);
    _qcCtrl = TextEditingController(text: _data.qcCode);
    _originZhCtrl = TextEditingController(text: _data.customOriginZh);
    _originEnCtrl = TextEditingController(text: _data.customOriginEn);
    _copiesCtrl = TextEditingController(text: _data.printCopies.toString());
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final templates = await TemplateStorage.loadTemplates();
    final draft = await TemplateStorage.loadDraft();
    final drivers = await DriverStorage.loadDrivers();
    final activeId = await DriverStorage.loadActiveDriverId(drivers);
    if (!mounted) return;
    setState(() {
      _templates = templates;
      _drivers = drivers;
      _activeDriverId = activeId;
      if (draft != null) {
        _applyData(draft, saveDraft: false);
      }
    });
  }

  void _applyData(CareLabelData next, {bool saveDraft = true}) {
    _data = next;
    _setTextIfChanged(_brandCtrl, next.brand);
    _setTextIfChanged(_styleCtrl, next.styleCode);
    _setTextIfChanged(_qcCtrl, next.qcCode);
    _setTextIfChanged(_originZhCtrl, next.customOriginZh);
    _setTextIfChanged(_originEnCtrl, next.customOriginEn);
    _setTextIfChanged(_copiesCtrl, next.printCopies.toString());
    if (saveDraft) {
      TemplateStorage.saveDraft(next);
    }
  }

  void _setTextIfChanged(TextEditingController ctrl, String value) {
    if (ctrl.text != value) {
      ctrl.text = value;
    }
  }

  void _updateData(CareLabelData next) {
    setState(() {
      _data = next;
    });
    TemplateStorage.saveDraft(next);
  }

  @override
  void dispose() {
    _brandCtrl.dispose();
    _styleCtrl.dispose();
    _qcCtrl.dispose();
    _originZhCtrl.dispose();
    _originEnCtrl.dispose();
    _copiesCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSaveTemplate() async {
    final suggested = _data.styleCode.trim().isNotEmpty
        ? _data.styleCode.trim()
        : '${_data.brand.trim().isEmpty ? "洗水唛" : _data.brand.trim()}-模板';

    final name = await showSaveTemplateDialog(
      context,
      suggestedName: suggested,
    );
    if (name == null || name.isEmpty) return;

    final now = DateTime.now();
    final existingIdx = _templates.indexWhere((t) => t.name == name);
    final updatedList = List<LabelTemplate>.from(_templates);
    final tpl = LabelTemplate(
      id: existingIdx >= 0
          ? updatedList[existingIdx].id
          : now.microsecondsSinceEpoch.toString(),
      name: name,
      updatedAt: now,
      data: _data,
    );

    if (existingIdx >= 0) {
      updatedList[existingIdx] = tpl;
    } else {
      updatedList.insert(0, tpl);
    }
    updatedList.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    await TemplateStorage.saveTemplates(updatedList);
    if (!mounted) return;
    setState(() => _templates = updatedList);
    _showToast('模板「$name」已保存到本机');
  }

  Future<void> _handleOpenTemplates() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return TemplateSheet(
            templates: _templates,
            onSaveCurrent: () async {
              Navigator.of(sheetCtx).pop();
              await _handleSaveTemplate();
            },
            onLoad: (tpl) {
              setState(() => _applyData(tpl.data));
              Navigator.of(sheetCtx).pop();
              _showToast('已调出模板「${tpl.name}」');
            },
            onDelete: (tpl) async {
              final next = _templates.where((e) => e.id != tpl.id).toList();
              await TemplateStorage.saveTemplates(next);
              if (!mounted) return;
              setState(() => _templates = next);
              setSheetState(() {});
              _showToast('已删除模板「${tpl.name}」');
            },
          );
        },
      ),
    );
  }

  Future<void> _handleOpenDrivers() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> persistAndRefresh(
            List<PrinterDriverProfile> nextDrivers, {
            String? nextActiveId,
            String? toastMsg,
          }) async {
            final resolvedActive = nextActiveId ?? _activeDriverId;
            await DriverStorage.saveDrivers(nextDrivers);
            await DriverStorage.saveActiveDriverId(resolvedActive);
            if (!mounted) return;
            setState(() {
              _drivers = nextDrivers;
              _activeDriverId = resolvedActive;
            });
            setSheetState(() {});
            if (toastMsg != null) _showToast(toastMsg);
          }

          return DriverManagerSheet(
            drivers: _drivers,
            activeDriverId: _activeDriverId,
            previewWidthMm: _data.labelWidth.mm,
            previewCopies: _data.printCopies,
            onInstallToggle: (driver, install) {
              final next = _drivers
                  .map(
                    (d) =>
                        d.id == driver.id ? d.copyWith(installed: install) : d,
                  )
                  .toList();
              persistAndRefresh(
                next,
                toastMsg: install
                    ? '已安装驱动「${driver.name}」'
                    : '已卸载驱动「${driver.name}」',
              );
            },
            onSetActive: (driver) {
              persistAndRefresh(
                _drivers,
                nextActiveId: driver.id,
                toastMsg: '已切换默认驱动为「${driver.name}」',
              );
            },
            onUpdateDriver: (updated) {
              final next = _drivers
                  .map((d) => d.id == updated.id ? updated : d)
                  .toList();
              persistAndRefresh(
                next,
                toastMsg: '已保存「${updated.name}」参数设置',
              );
            },
            onImportDriver: (imported) {
              final next = [..._drivers, imported];
              persistAndRefresh(
                next,
                nextActiveId: imported.id,
                toastMsg: '已安装并启用「${imported.name}」',
              );
            },
            onDeleteCustomDriver: (driver) {
              final next = _drivers.where((d) => d.id != driver.id).toList();
              persistAndRefresh(
                next,
                toastMsg: '已删除自定义驱动「${driver.name}」',
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _handlePrintPressed() async {
    if (_printing) return;
    if (!_data.isFabricValid) {
      setState(() => _activeTab = 1);
      _showToast(
        _data.fabricValidationMessage ?? '请先修正面料百分比总和为100%',
        isError: true,
      );
      return;
    }

    final driver = _activeDriver;
    setState(() => _printing = true);
    try {
      // 等待一帧确保隐藏打印画布与最新输入同步
      await WidgetsBinding.instance.endOfFrame;
      final result = await PrintDispatcher.dispatch(
        driver: driver,
        data: _data,
        printBoundaryKey: _printBoundaryKey,
      );
      if (!mounted) return;
      _showToast(result.message, isError: !result.success);
    } catch (e) {
      if (!mounted) return;
      _showToast('打印准备失败：$e', isError: true);
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  void _updateCopies(int value) {
    final clamped = value.clamp(1, 9999);
    _setTextIfChanged(_copiesCtrl, clamped.toString());
    _updateData(_data.copyWith(printCopies: clamped));
  }

  void _showToast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor:
              isError ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  String get _shortDriverName {
    final name = _activeDriver.name;
    if (name.contains('番茄')) return '番茄打印';
    if (name.contains('TSPL')) return 'TSPL';
    if (name.contains('CPCL')) return 'CPCL';
    if (name.contains('导出')) return '导出图片';
    return name.length > 6 ? '${name.substring(0, 6)}…' : name;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 14,
        title: Row(
          children: [
            const Flexible(
              child: Text(
                '服装洗水唛打印',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
            ),
            const SizedBox(width: 7),
            InkWell(
              onTap: _handleOpenDrivers,
              borderRadius: BorderRadius.circular(5),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: const Color(0xFF6EE7B7)),
                ),
                child: Text(
                  _shortDriverName,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF047857),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '打印驱动管理',
            visualDensity: VisualDensity.compact,
            onPressed: _handleOpenDrivers,
            icon: const Icon(
              Icons.extension_outlined,
              color: Color(0xFF334155),
            ),
          ),
          TextButton.icon(
            onPressed: _handleOpenTemplates,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: const Size(0, 36),
            ),
            icon: const Icon(Icons.folder_outlined, size: 17),
            label: Text(
              _templates.isEmpty ? '模板' : '模板(${_templates.length})',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          IconButton(
            tooltip: '保存为模板',
            visualDensity: VisualDensity.compact,
            onPressed: _handleSaveTemplate,
            icon: const Icon(
              Icons.bookmark_add_outlined,
              color: Color(0xFF1E40AF),
            ),
          ),
          const SizedBox(width: 2),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE2E8F0)),
        ),
      ),
      body: Stack(
        children: [
          // 屏幕外纯白底黑字打印画布（保证导出给番茄打印 / TSPL 的位图无阴影、无标尺）
          Positioned(
            left: -2000,
            top: 0,
            child: IgnorePointer(
              child: RepaintBoundary(
                key: _printBoundaryKey,
                child: Material(
                  color: Colors.white,
                  child: LabelPreviewCard(
                    data: _data,
                    showRuler: false,
                    printMode: true,
                  ),
                ),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 780;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 340,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: _buildPreviewPanel(collapsible: false),
                      ),
                    ),
                    const VerticalDivider(width: 1, color: Color(0xFFE2E8F0)),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: _buildEditorPanel(),
                      ),
                    ),
                  ],
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                child: Column(
                  children: [
                    _buildPreviewPanel(collapsible: true),
                    const SizedBox(height: 14),
                    _buildEditorPanel(),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildPreviewPanel({required bool collapsible}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      size: 17,
                      color: Color(0xFF475569),
                    ),
                    SizedBox(width: 6),
                    Text(
                      '标签实时预览',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _WidthSelector(
                      selected: _data.labelWidth,
                      onChanged: (w) =>
                          _updateData(_data.copyWith(labelWidth: w)),
                    ),
                    if (collapsible) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: _previewExpanded ? '收起预览' : '展开预览',
                        onPressed: () => setState(
                          () => _previewExpanded = !_previewExpanded,
                        ),
                        icon: Icon(
                          _previewExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!collapsible || _previewExpanded) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF2F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: LabelPreviewCard(data: _data),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEditorPanel() {
    final fabricError = !_data.isFabricValid;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  _TabBtn(
                    label: '基本信息',
                    selected: _activeTab == 0,
                    onTap: () => setState(() => _activeTab = 0),
                  ),
                  _TabBtn(
                    label: '面料成分',
                    selected: _activeTab == 1,
                    hasAlert: fabricError,
                    onTap: () => setState(() => _activeTab = 1),
                  ),
                  _TabBtn(
                    label: '洗护要求',
                    selected: _activeTab == 2,
                    onTap: () => setState(() => _activeTab = 2),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _activeTab == 0
                ? _buildBasicFields()
                : _activeTab == 1
                    ? FabricSelector(
                        entries: _data.fabrics,
                        onChanged: (list) =>
                            _updateData(_data.copyWith(fabrics: list)),
                      )
                    : CareCategoryPicker(
                        selectedIds: _data.selectedCareIds,
                        onSelected: (cat, id) {
                          final next = Map<CareCategory, String>.from(
                            _data.selectedCareIds,
                          );
                          next[cat] = id;
                          _updateData(_data.copyWith(selectedCareIds: next));
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicFields() {
    final isCustomOrigin = _data.originId == LabelCatalog.customOriginId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel('品牌名称（大字加粗显示）'),
        TextField(
          controller: _brandCtrl,
          decoration: _inputDecoration('例如：Hansey'),
          onChanged: (v) => _updateData(_data.copyWith(brand: v)),
        ),
        const SizedBox(height: 14),

        const _FieldLabel('货号'),
        TextField(
          controller: _styleCtrl,
          decoration: _inputDecoration('例如：HS-W26C466AE'),
          onChanged: (v) => _updateData(_data.copyWith(styleCode: v)),
        ),
        const SizedBox(height: 14),

        const _FieldLabel('产地（下拉选择，也可自定义）'),
        DropdownButtonFormField<String>(
          value: _data.originId,
          isExpanded: true,
          decoration: _inputDecoration('选择产地'),
          items: [
            ...LabelCatalog.origins.map(
              (o) => DropdownMenuItem(
                value: o.id,
                child: Text(o.displayText),
              ),
            ),
            const DropdownMenuItem(
              value: LabelCatalog.customOriginId,
              child: Text('自定义输入…'),
            ),
          ],
          onChanged: (val) {
            if (val == null) return;
            _updateData(_data.copyWith(originId: val));
          },
        ),
        if (isCustomOrigin) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _originZhCtrl,
                  decoration: _inputDecoration('中文，如 意大利制造'),
                  onChanged: (v) =>
                      _updateData(_data.copyWith(customOriginZh: v)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _originEnCtrl,
                  decoration: _inputDecoration('英文，如 Made in Italy'),
                  onChanged: (v) =>
                      _updateData(_data.copyWith(customOriginEn: v)),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),

        const _FieldLabel('质检号（自动显示为：质检：XX / QC:XX）'),
        TextField(
          controller: _qcCtrl,
          decoration: _inputDecoration('例如：01'),
          onChanged: (v) => _updateData(_data.copyWith(qcCode: v)),
        ),
        const SizedBox(height: 14),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 18,
                color: Color(0xFF475569),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '当前驱动：${_activeDriver.name}（${_activeDriver.dpi} DPI）\n如需更换或安装其他打印机驱动，点右上角「驱动」。',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    final driverLabel = _activeDriver.protocol == DriverProtocol.fanqieShare
        ? '用番茄打印'
        : '打印（$_shortDriverName）';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              const Text(
                '份数',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(width: 6),
              _SmallIconBtn(
                icon: Icons.remove,
                onTap: () => _updateCopies(_data.printCopies - 1),
              ),
              SizedBox(
                width: 46,
                child: TextField(
                  controller: _copiesCtrl,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                    border: InputBorder.none,
                  ),
                  onChanged: (v) {
                    final parsed = int.tryParse(v) ?? 1;
                    _updateData(
                      _data.copyWith(printCopies: parsed.clamp(1, 9999)),
                    );
                  },
                ),
              ),
              _SmallIconBtn(
                icon: Icons.add,
                onTap: () => _updateCopies(_data.printCopies + 1),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _printing ? null : _handlePrintPressed,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1E40AF),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: _printing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.print_outlined, size: 19),
                  label: Text(
                    _printing ? '生成中…' : driverLabel,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF1E40AF), width: 1.6),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  const _TabBtn({
    required this.label,
    required this.selected,
    required this.onTap,
    this.hasAlert = false,
  });

  final String label;
  final bool selected;
  final bool hasAlert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? const Color(0xFF1E40AF)
                      : const Color(0xFF475569),
                ),
              ),
              if (hasAlert) ...[
                const SizedBox(width: 4),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDC2626),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WidthSelector extends StatelessWidget {
  const _WidthSelector({
    required this.selected,
    required this.onChanged,
  });

  final LabelWidth selected;
  final ValueChanged<LabelWidth> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: LabelWidth.values.map((w) {
          final isSel = w == selected;
          return InkWell(
            onTap: () => onChanged(w),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isSel ? const Color(0xFF1E40AF) : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                w.label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isSel ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SmallIconBtn extends StatelessWidget {
  const _SmallIconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 34,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF1E293B)),
      ),
    );
  }
}
