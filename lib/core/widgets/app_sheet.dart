import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';

/// Shows a bottom sheet in the designs' style: a 32px top radius, the screen
/// background, a grab handle, and a dimmed scrim. It slides up over 550ms on
/// `cubic-bezier(.2,.9,.25,1)`, like the designs' `sheet` keyframes.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required double height,
  required WidgetBuilder builder,
}) {
  final colors = context.appColors;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: colors.textPrimary.withValues(alpha: 0.5),
    transitionDuration: const Duration(milliseconds: 550),
    pageBuilder: (sheetContext, _, _) {
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.9;
      return Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: double.infinity,
            height: height.clamp(0, maxHeight).toDouble(),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: colors.borderLight,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Builder(builder: builder),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, _, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: designSheet)),
        child: child,
      );
    },
  );
}
