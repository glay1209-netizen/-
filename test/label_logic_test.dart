import 'dart:convert';
import 'dart:typed_data';

import 'package:care_label_printer/models/care_label_data.dart';
import 'package:care_label_printer/models/care_options.dart';
import 'package:care_label_printer/models/printer_driver.dart';
import 'package:care_label_printer/services/label_raster_service.dart';
import 'package:care_label_printer/services/print_command_encoder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CareLabelData defaults & formatting', () {
    test('default label matches acceptance specification', () {
      final data = CareLabelData.defaults();
      expect(data.brand, 'Hansey');
      expect(data.styleCode, 'HS-W26C466AE');
      expect(data.fabricLineZh, '面料 100%棉');
      expect(data.fabricLineEn, 'Fabric 100% cotton');
      expect(data.originLine, '中国制造 / Made in China');
      expect(data.qcLine, '质检：01 / QC:01');
      expect(data.isFabricValid, isTrue);

      final cares = data.selectedCareOptions;
      expect(cares.length, 5);
      expect(cares[0].labelZh, '最高洗涤温度40℃');
      expect(cares[0].labelEn, 'maximum washing temperature 40°C');
      expect(cares[1].labelZh, '不可漂白');
      expect(cares[1].labelEn, 'do not bleach');
      expect(cares[2].labelZh, '悬挂晾干');
      expect(cares[2].labelEn, 'line drying');
      expect(cares[3].labelZh, '熨斗底板最高温度150℃');
      expect(cares[3].labelEn, 'iron at maximum sole plate temperature of 150°C');
      expect(cares[4].labelZh, '不可干洗');
      expect(cares[4].labelEn, 'do not dry-clean');
    });

    test('multi-fabric composition formatting and validation', () {
      final validBlend = CareLabelData.defaults().copyWith(
        fabrics: const [
          FabricEntry(materialId: 'cotton', percentage: 95),
          FabricEntry(materialId: 'elastane', percentage: 5),
        ],
      );
      expect(validBlend.isFabricValid, isTrue);
      expect(validBlend.fabricLineZh, '面料 95%棉 5%氨纶');
      expect(validBlend.fabricLineEn, 'Fabric 95% cotton 5% elastane');

      final invalidBlend = CareLabelData.defaults().copyWith(
        fabrics: const [
          FabricEntry(materialId: 'cotton', percentage: 80),
          FabricEntry(materialId: 'nylon', percentage: 10),
        ],
      );
      expect(invalidBlend.isFabricValid, isFalse);
      expect(invalidBlend.fabricValidationMessage, contains('90%'));
      expect(invalidBlend.fabricLineZh, '面料 80%棉 10%锦纶');
      expect(invalidBlend.fabricLineEn, 'Fabric 80% cotton 10% nylon');
    });

    test('template JSON roundtrip preserves all settings', () {
      final original = CareLabelData.defaults().copyWith(
        brand: 'TestBrand',
        styleCode: 'TB-001',
        labelWidth: LabelWidth.w50,
        printCopies: 20,
      );
      final encoded = LabelTemplate.encodeList([
        LabelTemplate(
          id: 't1',
          name: 'TB-001',
          updatedAt: DateTime(2026, 12, 28, 19, 0),
          data: original,
        ),
      ]);
      final decoded = LabelTemplate.decodeList(encoded);
      expect(decoded.length, 1);
      expect(decoded.first.name, 'TB-001');
      expect(decoded.first.data.brand, 'TestBrand');
      expect(decoded.first.data.labelWidth, LabelWidth.w50);
      expect(decoded.first.data.printCopies, 20);
    });
  });

  group('Printer driver & encoder', () {
    test('default catalog installs Fanqie driver first', () {
      final catalog = PrinterDriverProfile.defaultCatalog();
      expect(catalog.first.id, 'fanqie_default');
      expect(catalog.first.installed, isTrue);
      expect(catalog.first.protocol, DriverProtocol.fanqieShare);
    });

    test('mmToAlignedDots aligns to multiple of 8', () {
      expect(LabelRasterService.mmToAlignedDots(30, 203) % 8, 0);
      expect(LabelRasterService.mmToAlignedDots(40, 203) % 8, 0);
      expect(LabelRasterService.mmToAlignedDots(50, 300) % 8, 0);
    });

    test('TSPL and CPCL encoders produce valid headers', () {
      final driver = PrinterDriverProfile.defaultCatalog()
          .firstWhere((d) => d.protocol == DriverProtocol.tspl)
          .copyWith(installed: true);
      final bmp = MonochromeBitmap(
        widthPx: 320,
        heightPx: 400,
        bytesPerRow: 40,
        data: Uint8List(40 * 400),
        heightMm: 50,
      );
      final tspl = PrintCommandEncoder.encodeTspl(
        bitmap: bmp,
        driver: driver,
        widthMm: 40,
        copies: 3,
      );
      final tsplText = latin1.decode(tspl);
      expect(tsplText, contains('SIZE 40 mm, 50 mm'));
      expect(tsplText, contains('BITMAP 0,0,40,400,0,'));
      expect(tsplText, contains('PRINT 3,1'));

      final cpcl = PrintCommandEncoder.encodeCpcl(
        bitmap: bmp,
        driver: driver.copyWith(protocol: DriverProtocol.cpcl),
        copies: 2,
      );
      final cpclText = latin1.decode(cpcl);
      expect(cpclText, contains('! 0 203 203 416 2'));
      expect(cpclText, contains('CG 40 400 0 0 '));
    });
  });
}
