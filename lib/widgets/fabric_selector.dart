import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/label_catalog.dart';
import '../models/care_label_data.dart';

/// 面料成分选择器（点选材质 + 百分比输入 + 自动校验总和必须等于100%）
class FabricSelector extends StatefulWidget {
  const FabricSelector({
    super.key,
    required this.entries,
    required this.onChanged,
  });

  final List<FabricEntry> entries;
  final ValueChanged<List<FabricEntry>> onChanged;

  @override
  State<FabricSelector> createState() => _FabricSelectorState();
}

class _FabricSelectorState extends State<FabricSelector> {
  final Map<String, TextEditingController> _pctControllers = {};
  final TextEditingController _otherZhController = TextEditingController();
  final TextEditingController _otherEnController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _syncControllers();
  }

  @override
  void didUpdateWidget(covariant FabricSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllers();
  }

  void _syncControllers() {
    final activeIds = widget.entries.map((e) => e.materialId).toSet();
    _pctControllers.removeWhere((key, ctrl) {
      if (!activeIds.contains(key)) {
        ctrl.dispose();
        return true;
      }
      return false;
    });

    for (final entry in widget.entries) {
      final ctrl = _pctControllers.putIfAbsent(
        entry.materialId,
        () => TextEditingController(text: entry.percentage.toString()),
      );
      final target = entry.percentage.toString();
      if (!(ctrl.text.isEmpty && entry.percentage == 0) &&
          ctrl.text != target &&
          int.tryParse(ctrl.text) != entry.percentage) {
        ctrl.text = target;
      }
      if (entry.materialId == 'other') {
        if (_otherZhController.text != entry.customZh) {
          _otherZhController.text = entry.customZh;
        }
        if (_otherEnController.text != entry.customEn) {
          _otherEnController.text = entry.customEn;
        }
      }
    }
  }

  @override
  void dispose() {
    for (final ctrl in _pctControllers.values) {
      ctrl.dispose();
    }
    _otherZhController.dispose();
    _otherEnController.dispose();
    super.dispose();
  }

  void _toggleMaterial(String materialId) {
    final next = List<FabricEntry>.from(widget.entries);
    final idx = next.indexWhere((e) => e.materialId == materialId);
    if (idx >= 0) {
      next.removeAt(idx);
    } else {
      final currentTotal = next.fold(0, (s, e) => s + e.percentage);
      final remain = (100 - currentTotal).clamp(0, 100);
      next.add(FabricEntry(materialId: materialId, percentage: remain));
    }
    widget.onChanged(next);
  }

  void _updatePercentage(String materialId, int value) {
    final clamped = value.clamp(0, 100);
    final next = widget.entries.map((e) {
      if (e.materialId == materialId) {
        return e.copyWith(percentage: clamped);
      }
      return e;
    }).toList();
    widget.onChanged(next);
  }

  void _updateOtherCustom({String? zh, String? en}) {
    final next = widget.entries.map((e) {
      if (e.materialId == 'other') {
        return e.copyWith(customZh: zh, customEn: en);
      }
      return e;
    }).toList();
    widget.onChanged(next);
  }

  void _autoFillRemaining(String materialId) {
    final othersSum = widget.entries
        .where((e) => e.materialId != materialId)
        .fold(0, (s, e) => s + e.percentage);
    _updatePercentage(materialId, (100 - othersSum).clamp(0, 100));
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.entries.fold(0, (s, e) => s + e.percentage);
    final isValid = widget.entries.isNotEmpty && total == 100;
    final selectedIds = widget.entries.map((e) => e.materialId).toSet();

    final String statusText;
    if (widget.entries.isEmpty) {
      statusText = '请至少点选一种材质';
    } else if (total == 100) {
      statusText = '总计 100%，校验通过';
    } else if (total < 100) {
      statusText = '当前总和 $total%，必须等于 100%（还差 ${100 - total}%）';
    } else {
      statusText = '当前总和 $total%，必须等于 100%（超出 ${total - 100}%）';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 总和校验提示条
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isValid ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isValid ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5),
            ),
          ),
          child: Row(
            children: [
              Icon(
                isValid ? Icons.check_circle : Icons.error,
                size: 18,
                color: isValid ? const Color(0xFF059669) : const Color(0xFFDC2626),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color:
                        isValid ? const Color(0xFF047857) : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 13种材质点选区
        const Text(
          '点击选择材质（可多选）',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: LabelCatalog.materials.map((mat) {
            final selected = selectedIds.contains(mat.id);
            return InkWell(
              onTap: () => _toggleMaterial(mat.id),
              borderRadius: BorderRadius.circular(8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFF1E40AF) : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected
                        ? const Color(0xFF1E40AF)
                        : const Color(0xFFCBD5E1),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      const Icon(Icons.check, size: 15, color: Colors.white),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      mat.displayNameZh,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // 已选材质的百分比输入卡片
        if (widget.entries.isNotEmpty) ...[
          const Text(
            '设置每种材质百分比',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 8),
          ...widget.entries.map((entry) {
            final mat = entry.material;
            final ctrl = _pctControllers[entry.materialId]!;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mat.displayNameZh,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              entry.displayEn,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // 减少 5%
                      _StepBtn(
                        icon: Icons.remove,
                        onTap: () => _updatePercentage(
                          entry.materialId,
                          entry.percentage - 5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 64,
                        child: TextField(
                          controller: ctrl,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            suffixText: '%',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 9,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: Color(0xFFCBD5E1)),
                            ),
                          ),
                          onChanged: (val) {
                            final parsed = int.tryParse(val) ?? 0;
                            _updatePercentage(entry.materialId, parsed);
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      // 增加 5%
                      _StepBtn(
                        icon: Icons.add,
                        onTap: () => _updatePercentage(
                          entry.materialId,
                          entry.percentage + 5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      // 一键移除
                      IconButton(
                        tooltip: '移除',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _toggleMaterial(entry.materialId),
                        icon: const Icon(
                          Icons.close,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  if (!isValid) ...[
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                        ),
                        onPressed: () => _autoFillRemaining(entry.materialId),
                        icon: const Icon(Icons.auto_fix_high, size: 14),
                        label: const Text(
                          '自动补齐到100%',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                  if (entry.materialId == 'other') ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _otherZhController,
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: '自定义中文名',
                              hintText: '如 再生纤维',
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onChanged: (v) => _updateOtherCustom(zh: v),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _otherEnController,
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: '自定义英文名',
                              hintText: '如 recycled fiber',
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onChanged: (v) => _updateOtherCustom(en: v),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, required this.onTap});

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
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF1E293B)),
      ),
    );
  }
}
