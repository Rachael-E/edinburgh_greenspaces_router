import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class IconToImageConverter {
  static Future<Uint8List> iconToBytes({
    required IconData icon,
    double size = 48,
    Color color = Colors.red,
    Color? backgroundColor,
    double devicePixelRatio = 3.0,
  }) async {
    final double width = size;
    final double height = size * 1.5; // Make the image taller for pin anchor

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    if (backgroundColor != null) {
      final paint = Paint()..color = backgroundColor;
      canvas.drawRect(Rect.fromLTWH(0, 0, width, height), paint);
    }

    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: size,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    // Draw the icon at the bottom center of the image
    final double dx = (width - textPainter.width) / 2;
    final double dy = height - textPainter.height;
    textPainter.paint(canvas, Offset(dx, dy));

    final picture = recorder.endRecording();
    final img = await picture.toImage(
      (width * devicePixelRatio).toInt(),
      (height * devicePixelRatio).toInt(),
    );
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }
}
