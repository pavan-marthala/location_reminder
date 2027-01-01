import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Icon paths from the designs, for use with [AppSvgIcon].
abstract final class AppIconPaths {
  /// Navigation arrow (the alarm and splash "arrived" mark).
  static const navigation = '<path d="M4 11.5L20 4l-7.5 16-2-6.5z"/>';

  /// Map pin.
  static const mapPin =
      '<path d="M12 21s-7-6.2-7-11a7 7 0 0114 0c0 4.8-7 11-7 11z"/><circle cx="12" cy="10" r="2.4"/>';

  /// Check mark.
  static const check = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';

  /// Snooze: an alarm clock with motion marks.
  static const snooze =
      '<circle cx="12" cy="13" r="7.5"/><path d="M9.5 10.5h5l-5 5h5M4 6l3-2.5M20 6l-3-2.5"/>';

  /// Back chevron.
  static const chevronLeft = '<path d="M15 18l-6-6 6-6"/>';

  /// Forward chevron.
  static const chevronRight = '<path d="M9 18l6-6-6-6"/>';

  /// Monitoring: concentric rings with a sweep hand.
  static const radar =
      '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="4.5"/><path d="M12 12l6-6"/>';

  /// Music note, for the alarm tone.
  static const musicNote =
      '<path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/>';

  /// Equaliser bars, for the selected tone.
  static const equalizer = '<path d="M5 9v6M9 6v12M13 10v4M17 7v10M21 11v2"/>';

  /// Play triangle. Use with `filled: true`.
  static const play = '<path d="M7 5l12 7-12 7z"/>';

  /// Stop square. Use with `filled: true`.
  static const stop = '<rect x="6" y="6" width="12" height="12" rx="2"/>';

  /// Info in a circle.
  static const info =
      '<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>';

  /// Warning triangle.
  static const warning = '<path d="M12 3l10 18H2z"/><path d="M12 10v4M12 17h.01"/>';

  /// Activity line.
  static const activity = '<path d="M3 12h4l2-6 4 12 2-6h6"/>';

  /// Full-screen window.
  static const fullScreen =
      '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="M8 10l4 4 4-4"/>';

  /// Bell.
  static const bell =
      '<path d="M6 16v-5a6 6 0 1112 0v5l2 2H4z"/><path d="M10 21a2 2 0 004 0"/>';

  /// Folder.
  static const folder =
      '<path d="M3 7a2 2 0 012-2h4l2 2h8a2 2 0 012 2v8a2 2 0 01-2 2H5a2 2 0 01-2-2z"/>';

  /// Person.
  static const person =
      '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-4 4-6 8-6s7 2 8 6"/>';

  /// Code brackets.
  static const code = '<path d="M8 7l-5 5 5 5M16 7l5 5-5 5"/>';

  /// External link.
  static const externalLink =
      '<path d="M14 4h6v6M20 4l-9 9M18 14v6H4V6h6"/>';

  /// Bug.
  static const bug =
      '<rect x="8" y="7" width="8" height="12" rx="4"/><path d="M12 7V4M4 12h4M16 12h4M5 7l3 2M19 7l-3 2M5 18l3-2M19 18l-3-2"/>';

  /// Document.
  static const document =
      '<path d="M6 3h9l4 4v14H6z"/><path d="M9 12h6M9 16h6"/>';

  /// Shield.
  static const shield =
      '<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/>';

  /// Mail envelope.
  static const mail =
      '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 7l9 6 9-6"/>';
}

/// A 24 x 24 icon drawn from SVG path data, in the designs' style: round caps
/// and joins. [body] is the inner SVG markup, such as `<path d="..."/>`. With
/// [filled], shapes are filled in [color] instead of stroked.
class AppSvgIcon extends StatelessWidget {
  final String body;
  final Color color;
  final double size;
  final double stroke;
  final bool filled;

  const AppSvgIcon({
    super.key,
    required this.body,
    required this.color,
    this.size = 20,
    this.stroke = 2.1,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final hex = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final fill = filled ? hex : 'none';
    final markup =
        '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="$fill" stroke="$hex" stroke-width="$stroke" stroke-linecap="round" stroke-linejoin="round">$body</svg>';
    return SvgPicture.string(markup, width: size, height: size);
  }
}
