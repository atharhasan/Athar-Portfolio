// Cuts the app icons out of the full brand lockup.
//
//   dart run tool/generate_brand_icons.dart
//   dart run flutter_launcher_icons
//
// The lockup is a poster: emblem, wordmark, tagline, tech glyphs. An app icon
// is 16-48px of pixels, so everything but the emblem has to go, and the emblem
// has to be enlarged to fill the frame.
import 'dart:io';

import 'package:image/image.dart';

/// Window to hunt for the emblem in, as fractions of the source.
///
/// Bounded on purpose rather than scanning the whole canvas: below [searchTop]
/// sits the wordmark, and outside the horizontal band sit the `< />` brackets.
/// Both are wider than the ring, so including them would force the square crop
/// to grow vertically and swallow the text again.
const double searchLeft = 0.22;
const double searchRight = 0.78;
const double searchTop = 0.08;
const double searchBottom = 0.66;

/// Breathing room around the detected emblem.
const double cropPadding = 1.03;

/// App icon artwork should fill most of the frame; adaptive-icon foregrounds
/// are masked and inset by the launcher, so they need to be smaller.
const double iconFill = 0.94;
const double foregroundFill = 0.62;

const int outputSize = 1024;

/// Pixels this dark are treated as background when building the transparent
/// foreground. The canvas is near-black (#05070F-ish); the violet artwork sits
/// well above it.
const int backgroundLuminanceCutoff = 42;

void main() {
  final sourceFile = File('assets/brand/logo_full.png');
  if (!sourceFile.existsSync()) {
    stderr.writeln('Missing ${sourceFile.path}');
    exitCode = 1;
    return;
  }

  final source = decodePng(sourceFile.readAsBytesSync());
  if (source == null) {
    stderr.writeln('Could not decode ${sourceFile.path}');
    exitCode = 1;
    return;
  }

  stdout.writeln('source ${source.width}x${source.height}');

  final bounds = _findEmblemBounds(source);
  final side = (bounds.longestSide * cropPadding).round();
  final left = (bounds.centerX - side / 2).round().clamp(0, source.width - side);
  final top = (bounds.centerY - side / 2).round().clamp(0, source.height - side);

  stdout.writeln(
    'emblem ${bounds.width}x${bounds.height} centred at '
    '(${bounds.centerX.round()}, ${bounds.centerY.round()})',
  );
  stdout.writeln('cropping ${side}x$side at ($left, $top)');

  final emblem = copyCrop(source, x: left, y: top, width: side, height: side);

  _writeIcon(
    emblem: emblem,
    fill: iconFill,
    background: ColorRgba8(5, 7, 15, 255),
    path: 'assets/brand/app_icon.png',
  );

  _writeIcon(
    emblem: _keyOutBackground(emblem),
    fill: foregroundFill,
    background: ColorRgba8(0, 0, 0, 0),
    path: 'assets/brand/app_icon_foreground.png',
  );
}

/// Bounding box of the lit pixels inside the search window.
class _Bounds {
  const _Bounds(this.left, this.top, this.right, this.bottom);

  final int left;
  final int top;
  final int right;
  final int bottom;

  int get width => right - left;
  int get height => bottom - top;
  double get centerX => (left + right) / 2;
  double get centerY => (top + bottom) / 2;
  int get longestSide => width > height ? width : height;
}

_Bounds _findEmblemBounds(Image source) {
  final fromX = (source.width * searchLeft).round();
  final toX = (source.width * searchRight).round();
  final fromY = (source.height * searchTop).round();
  final toY = (source.height * searchBottom).round();

  var left = toX;
  var top = toY;
  var right = fromX;
  var bottom = fromY;

  for (var y = fromY; y < toY; y++) {
    for (var x = fromX; x < toX; x++) {
      if (getLuminance(source.getPixel(x, y)) <= backgroundLuminanceCutoff) {
        continue;
      }
      if (x < left) left = x;
      if (x > right) right = x;
      if (y < top) top = y;
      if (y > bottom) bottom = y;
    }
  }

  if (right <= left || bottom <= top) {
    throw StateError('No artwork found in the search window');
  }
  return _Bounds(left, top, right, bottom);
}

/// Scales the emblem to [fill] of a square canvas and centres it.
void _writeIcon({
  required Image emblem,
  required double fill,
  required Color background,
  required String path,
}) {
  final artworkSize = (outputSize * fill).round();
  final scaled = copyResize(
    emblem,
    width: artworkSize,
    height: artworkSize,
    interpolation: Interpolation.cubic,
  );

  final canvas = Image(width: outputSize, height: outputSize, numChannels: 4)
    ..clear(background);
  final offset = ((outputSize - artworkSize) / 2).round();

  compositeImage(canvas, scaled, dstX: offset, dstY: offset);

  File(path).writeAsBytesSync(encodePng(canvas));
  stdout.writeln('wrote $path (${outputSize}x$outputSize, artwork ${(fill * 100).round()}%)');
}

/// Fades the near-black canvas to transparent while keeping the glow around
/// the strokes — a hard cutoff would leave a jagged halo on the ring.
Image _keyOutBackground(Image source) {
  final result = source.convert(numChannels: 4);

  for (final pixel in result) {
    final luminance = getLuminance(pixel);
    if (luminance <= backgroundLuminanceCutoff) {
      pixel.a = 0;
    } else if (luminance < backgroundLuminanceCutoff * 2) {
      // Ramp the alpha across the glow so edges stay soft.
      final t = (luminance - backgroundLuminanceCutoff) / backgroundLuminanceCutoff;
      pixel.a = (255 * t).clamp(0, 255);
    }
  }

  return result;
}
