import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';

/// Shows a bottom sheet in the designs' style: a 32px top radius, the screen
/// background, a grab handle, and a dimmed scrim.
///
/// The sheet slides up over 550ms on `cubic-bezier(.2,.9,.25,1)`, like the
/// designs' `sheet` keyframes. The scrim fades in over the first 350ms, like
/// the designs' `fade .35s` layer. A null [height] sizes the sheet to its
/// content. [scrimColor] defaults to the ink colour at 50%.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  double? height,
  EdgeInsets padding = const EdgeInsets.fromLTRB(20, 12, 20, 30),
  Color? scrimColor,
  required WidgetBuilder builder,
}) {
  final colors = context.appColors;
  const slide = Duration(milliseconds: 550);
  const scrim = Duration(milliseconds: 350);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    // The scrim is drawn in transitionBuilder so it can fade on its own timing.
    barrierColor: Colors.transparent,
    transitionDuration: slide,
    pageBuilder: (sheetContext, _, _) {
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.9;
      final sized = height != null;
      final handle = Center(
        child: Container(
          width: 40,
          height: 5,
          decoration: BoxDecoration(
            color: colors.borderLight,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      );
      return Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: double.infinity,
            height: sized ? height.clamp(0, maxHeight).toDouble() : null,
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            padding: padding,
            child: Column(
              mainAxisSize: sized ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                handle,
                if (sized)
                  Expanded(
                    child: SingleChildScrollView(
                      child: Builder(builder: builder),
                    ),
                  )
                else
                  Builder(builder: builder),
              ],
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, _, child) {
      final scrimFade = CurvedAnimation(
        parent: animation,
        curve: Interval(0, scrim.inMilliseconds / slide.inMilliseconds, curve: Curves.ease),
      );
      return Stack(
        children: [
          Positioned.fill(
            child: FadeTransition(
              opacity: scrimFade,
              child: ColoredBox(
                color: scrimColor ?? colors.textPrimary.withValues(alpha: 0.5),
              ),
            ),
          ),
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: designSheet)),
            child: child,
          ),
        ],
      );
    },
  );
}
