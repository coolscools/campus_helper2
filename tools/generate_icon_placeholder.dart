import 'dart:io';
import 'dart:ui' as ui;
import 'package:path/path.dart' as p;

// Quick script to generate a simple placeholder icon (blue background, white CH text)
// Usage (optional): dart .\tools\generate_icon_placeholder.dart
// It writes assets/icons/app_icon.png and app_icon_foreground.png

Future<void> main() async {
  final outDir = Directory(p.join('assets', 'icons'));
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  await _generateIcon(
    p.join(outDir.path, 'app_icon.png'),
    background: const ui.Color(0xFF1976D2), // Blue 700
    drawCircle: true,
  );

  await _generateIcon(
    p.join(outDir.path, 'app_icon_foreground.png'),
    background: const ui.Color(0x00000000), // transparent
    drawCircle: false,
  );

  stdout.writeln('Wrote placeholder icons to ${outDir.path}');
}

Future<void> _generateIcon(String path,
    {required ui.Color background, required bool drawCircle}) async {
  const size = 1024;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(
      recorder, ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()));

  final paint = ui.Paint()..color = background;
  canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()), paint);

  // Circle accent for square icon variant
  if (drawCircle) {
    final circlePaint = ui.Paint()..color = const ui.Color(0xFF1565C0);
    canvas.drawCircle(ui.Offset(size / 2, size / 2), size * 0.38, circlePaint);
  }

  // Draw 'CH' text
  final textPainter = ui.ParagraphBuilder(
    ui.ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: 520,
        fontWeight: ui.FontWeight.w700),
  )
    ..pushStyle(ui.TextStyle(color: const ui.Color(0xFFFFFFFF)))
    ..addText('CH');
  final paragraph = textPainter.build()
    ..layout(ui.ParagraphConstraints(width: size.toDouble()));

  final textOffset = ui.Offset(0, (size - paragraph.height) / 2);
  canvas.drawParagraph(paragraph, textOffset);

  final picture = recorder.endRecording();
  final img = await picture.toImage(size, size);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) return;
  final file = File(path);
  await file.writeAsBytes(bytes.buffer.asUint8List());
}
