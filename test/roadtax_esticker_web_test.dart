// Regression test for the web runtime bug fixed in lib/src/sticker.dart:
// ui.ImageDescriptor.encoded() throws "Unsupported operation:
// ImageDescriptor.width is not supported on web". This only reproduces when
// createSticker() is given a real encoded background image (the app always
// does), so it must pass roadTaxBackgroundTemplateImage, unlike the sibling
// test in roadtax_esticker_test.dart. Run with `flutter test --platform
// chrome` to exercise the real web engine, not just the VM.
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lao_roadtax_eticker/lao_roadtax_eticker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    "create road tax sticker with a background image (web-safe decode path)",
    () async {
      final background = img.Image(width: 1004, height: 632);
      img.fill(background, color: background.getColor(255, 255, 255));
      final backgroundBytes = Uint8List.fromList(img.encodePng(background));
      final backgroundImage = ByteData.view(backgroundBytes.buffer);

      final LaoRoadTaxSticker createSticker =
          CreateLaoRoadTaxSticker(roadTaxBackgroundTemplateImage: backgroundImage);

      final sticker = await createSticker.createSticker(
        RoadTaxData(
          vehicleCode: "01",
          vehicleName: "ລົດຈັກ",
          licensePlateNumber: "ຍຫ 5578",
          licenseTypeName: "ເອກະຊົນ",
          province: "ກຳແພງນະຄອນ",
          chassisNumber: "RLHHC1207BY468177",
          engineDisplacement: "200",
          barcode: "M191090001020",
          amount: "1000",
          year: "2023",
          time: DateTime.now(),
        ),
      );

      expect(sticker, isNotNull);
      expect(sticker!.lengthInBytes, greaterThan(0));
    },
  );
}
