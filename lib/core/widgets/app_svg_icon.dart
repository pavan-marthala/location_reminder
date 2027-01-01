import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A 24 x 24 line icon drawn from SVG path data, in the designs' style:
/// round caps and joins, no fill. [body] is the inner SVG markup, such as
/// `<path d="..."/>`.
class AppSvgIcon extends StatelessWidget {
  final String body;
  final Color color;
  final double size;
  final double stroke;

  const AppSvgIcon({
    super.key,
    required this.body,
    required this.color,
    this.size = 20,
    this.stroke = 2.1,
  });

  @override
  Widget build(BuildContext context) {
    final hex = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final markup =
        '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="$hex" stroke-width="$stroke" stroke-linecap="round" stroke-linejoin="round">$body</svg>';
    return SvgPicture.string(markup, width: size, height: size);
  }
}
