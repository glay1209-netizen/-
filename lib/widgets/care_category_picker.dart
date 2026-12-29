import 'package:flutter/material.dart';

import '../data/label_catalog.dart';
import '../models/care_options.dart';
import 'care_symbol_painter.dart';

/// 5大类洗护要求可视化点选器（带 ISO 3758 符号与中英文对照）
class CareCategoryPicker extends StatelessWidget {
  const CareCategoryPicker({
    super.key,
    required this.selectedIds,
    required this.onSelected,
  });

  final Map<CareCategory, String> selectedIds;
  final void Function(CareCategory category, String optionId) onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: CareCategory.values.map((category) {
        final options = LabelCatalog.careOptions[category]!;
        final currentId = selectedIds[category] ?? options.first.id;
        final current = LabelCatalog.findCareOption(category, currentId);

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E40AF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      category.labelZh,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${current.labelZh} / ${current.labelEn}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: options.map((opt) {
                  final selected = opt.id == current.id;
                  return InkWell(
                    onTap: () => onSelected(category, opt.id),
                    borderRadius: BorderRadius.circular(10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 96,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFFEFF6FF)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF1E40AF)
                              : const Color(0xFFCBD5E1),
                          width: selected ? 1.8 : 1.0,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CareSymbolIcon(
                            optionId: opt.id,
                            size: 28,
                            color: selected
                                ? const Color(0xFF1E3A8A)
                                : const Color(0xFF1F2937),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            opt.shortZh,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? const Color(0xFF1E3A8A)
                                  : const Color(0xFF334155),
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
