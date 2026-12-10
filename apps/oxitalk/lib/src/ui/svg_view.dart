import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../matrix/api/matrix.dart';

/// The largest SVG shown in the app (10 MiB); a bigger one opens in another app. A drawing
/// is rarely over a megabyte, and parsing one is done on the device's CPU.
const svgViewLimit = 10 * 1024 * 1024;

/// Whether [media] is an SVG drawing, by its type or its name: an image or a file.
/// A compressed `.svgz` isn't: it opens in another app.
bool isSvgMedia(MediaInfo media) {
  final type = media.mimeType?.split(';').first.trim().toLowerCase();
  return type == 'image/svg+xml' ||
      media.filename.toLowerCase().endsWith('.svg');
}

/// Whether [bytes] are an SVG drawing: XML whose start mentions an `<svg` element. Read
/// from the bytes, so a drawing sent without a type, or a server's thumbnail that is the
/// drawing itself, still shows.
bool looksLikeSvg(Uint8List bytes) {
  final head = latin1
      .decode(bytes.length > 2048 ? bytes.sublist(0, 2048) : bytes)
      .replaceFirst('\u00EF\u00BB\u00BF', '') // a UTF-8 byte order mark
      .trimLeft();
  return head.startsWith('<') && head.toLowerCase().contains('<svg');
}

/// An SVG drawing, drawn as vectors (sharp at any zoom), on a light card: most drawings
/// are dark lines on nothing, which on a dark screen would be invisible.
///
/// Safe to show from anyone: flutter_svg only draws. There is no script, no CSS, and an
/// `<image>` is drawn only from data inside the file, never fetched from an address.
class SvgView extends StatelessWidget {
  const SvgView(
    this.bytes, {
    required this.onError,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    super.key,
  });

  final Uint8List bytes;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// What shows when the file isn't a drawing flutter_svg can read.
  final WidgetBuilder onError;

  @override
  Widget build(BuildContext context) => ColoredBox(
    key: const Key('svg'),
    color: Colors.white,
    child: SvgPicture.memory(
      bytes,
      width: width,
      height: height,
      fit: fit,
      // Not on the light card: that is for drawings.
      errorBuilder: (context, _, _) =>
          ColoredBox(color: Colors.black, child: onError(context)),
    ),
  );
}

/// [bytes], an SVG drawing, as a PNG whose longer side is [longSide] pixels, on white,
/// for the clipboard. Throws a [StateError] for a drawing that can't be read.
Future<Uint8List> svgToPng(Uint8List bytes, {int longSide = 2048}) async {
  final PictureInfo info;
  try {
    info = await vg.loadPicture(SvgBytesLoader(bytes), null);
  } on Object catch (error) {
    throw StateError('not an SVG drawing: $error');
  }
  try {
    final size = info.size;
    if (size.isEmpty) throw StateError('an SVG drawing without a size');
    final scale =
        longSide / (size.width > size.height ? size.width : size.height);
    final width = (size.width * scale).round().clamp(1, longSide);
    final height = (size.height * scale).round().clamp(1, longSide);
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(Colors.white, BlendMode.src)
      ..scale(scale)
      ..drawPicture(info.picture);
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) throw StateError('not an image');
    return data.buffer.asUint8List();
  } finally {
    info.picture.dispose();
  }
}
