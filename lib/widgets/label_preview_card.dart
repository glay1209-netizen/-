import 'package:flutter/material.dart';

import '../models/care_label_data.dart';
import 'care_symbol_painter.dart';

/// 竖版长条服装水洗标实时预览组件（按 30mm / 40mm / 50mm 真实宽度比例缩放）
class LabelPreviewCard extends StatelessWidget {
  const LabelPreviewCard({
    super.key,
    required this.data,
    this.showRuler = true,
    this.printMode = false,
  });

  final CareLabelData data;
  final bool showRuler;

  /// 打印导出模式：纯白底黑字、无阴影、无标尺、无车缝虚线、无红框提示
  final bool printMode;

  /// 以 40mm 为基准（192px），严格按真实物理比例换算预览宽度：
  /// 30mm -> 144px，40mm -> 192px，50mm -> 240px
  double get _previewWidth => data.labelWidth.mm * 4.8;

  /// 字体及图标缩放因子，确保 30mm 窄标不溢出且 50mm 宽标饱满
  double get _scale => data.labelWidth.mm / 40.0;

  @override
  Widget build(BuildContext context) {
    final width = _previewWidth;
    final s = _scale;
    final careItems = data.selectedCareOptions;
    final fabricInvalid = !printMode && !data.isFabricValid;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showRuler && !printMode) ...[
          _WidthRuler(width: width, label: data.labelWidth.label),
          const SizedBox(height: 6),
        ],
        AnimatedContainer(
          duration: printMode
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: width,
          padding: EdgeInsets.fromLTRB(10 * s, 14 * s, 10 * s, 16 * s),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: printMode ? BorderRadius.zero : BorderRadius.circular(4),
            border: printMode
                ? null
                : Border.all(color: const Color(0xFFD1D5DB), width: 1),
            boxShadow: printMode
                ? null
                : const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 顶部车缝留白提示线（仅预览显示，打印导出隐藏）
              if (!printMode)
                Container(
                  width: width * 0.42,
                  height: 1.5,
                  margin: EdgeInsets.only(bottom: 10 * s),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),

              // 1. 品牌名（大字加粗）
              Text(
                data.brand.trim().isEmpty ? '品牌名称' : data.brand.trim(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22 * s,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  letterSpacing: 0.4 * s,
                  height: 1.12,
                ),
              ),
              SizedBox(height: 5 * s),

              // 2. 货号
              Text(
                data.styleCode.trim().isEmpty ? '--' : data.styleCode.trim(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5 * s,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                  letterSpacing: 0.35 * s,
                  height: 1.25,
                ),
              ),
              SizedBox(height: 10 * s),

              // 3. 面料成分（中英文两行）
              Container(
                width: double.infinity,
                padding: fabricInvalid
                    ? EdgeInsets.symmetric(horizontal: 4 * s, vertical: 3 * s)
                    : EdgeInsets.zero,
                decoration: fabricInvalid
                    ? BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: const Color(0xFFDC2626),
                          width: 0.8,
                        ),
                      )
                    : null,
                child: Column(
                  children: [
                    Text(
                      data.fabricLineZh,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10.2 * s,
                        fontWeight: FontWeight.w600,
                        color: fabricInvalid
                            ? const Color(0xFFB91C1C)
                            : Colors.black,
                        height: 1.32,
                      ),
                    ),
                    SizedBox(height: 1.5 * s),
                    Text(
                      data.fabricLineEn,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 8.6 * s,
                        fontWeight: FontWeight.w500,
                        color: fabricInvalid
                            ? const Color(0xFFB91C1C)
                            : const Color(0xFF1F2937),
                        height: 1.28,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8 * s),

              // 4. 产地（中英文）
              Text(
                data.originLine,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.0 * s,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF111827),
                  height: 1.3,
                ),
              ),
              SizedBox(height: 9 * s),

              // 5. 分隔线
              Container(
                width: double.infinity,
                height: 1.0,
                color: Colors.black,
              ),
              SizedBox(height: 9 * s),

              // 6. 5个 ISO 3758 洗护符号横排
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: careItems.map((item) {
                  return CareSymbolIcon(
                    optionId: item.id,
                    size: 25 * s,
                    color: Colors.black,
                    strokeScale: 1.05,
                  );
                }).toList(),
              ),
              SizedBox(height: 9 * s),

              // 7. 每条洗护要求中英文对照（两行）
              ...careItems.map((item) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 5.5 * s),
                  child: Column(
                    children: [
                      Text(
                        item.labelZh,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 8.8 * s,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                          height: 1.26,
                        ),
                      ),
                      Text(
                        item.labelEn,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 6.9 * s,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF1F2937),
                          height: 1.24,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              SizedBox(height: 5 * s),

              // 8. 质检号
              Text(
                data.qcLine,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.2 * s,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                  letterSpacing: 0.25 * s,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
        if (fabricInvalid) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFCA5A5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 14,
                  color: Color(0xFFDC2626),
                ),
                const SizedBox(width: 4),
                Text(
                  data.fabricValidationMessage ?? '面料总和需等于100%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _WidthRuler extends StatelessWidget {
  const _WidthRuler({required this.width, required this.label});

  final double width;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: width,
      child: Row(
        children: [
          Container(width: 1, height: 8, color: const Color(0xFF64748B)),
          const Expanded(
            child: Divider(
              height: 1,
              thickness: 1,
              color: Color(0xFF94A3B8),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '宽 $label',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
            ),
          ),
          const Expanded(
            child: Divider(
              height: 1,
              thickness: 1,
              color: Color(0xFF94A3B8),
            ),
          ),
          Container(width: 1, height: 8, color: const Color(0xFF64748B)),
        ],
      ),
    );
  }
}
