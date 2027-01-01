import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_entity.dart';

/// Visual state of a reminder card, derived from `status` and `isEnabled`.
enum _CardState { active, snoozed, triggered, disabled, completed }

class ReminderCard extends StatelessWidget {
  final ReminderEntity reminder;

  /// Last known device position. Distance is hidden while this is null.
  final Position? currentPosition;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const ReminderCard({
    super.key,
    required this.reminder,
    this.currentPosition,
    this.onToggle,
    this.onDelete,
    this.onTap,
  });

  _CardState get _cardState {
    if (reminder.status == 'completed') return _CardState.completed;
    if (!reminder.isEnabled) return _CardState.disabled;
    switch (reminder.status) {
      case 'triggered':
        return _CardState.triggered;
      case 'snoozed':
        return _CardState.snoozed;
      default:
        return _CardState.active;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final now = DateTime.now();
    final state = _cardState;
    final hasPlaceName = (reminder.locationName ?? '').trim().isNotEmpty;
    final hasDescription = (reminder.description ?? '').trim().isNotEmpty;
    final dimmed =
        state == _CardState.completed || state == _CardState.disabled;
    final trailing = _buildTrailing(context, state);
    final distance = _distanceMeters;
    // "Near" = an active reminder within 2 km. Its icon pulses, like the design's nearp.
    final isNear = state == _CardState.active && distance != null && distance <= 2000;

    return Dismissible(
      key: ValueKey(reminder.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: colors.error.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.error.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.delete_outline_rounded,
            color: colors.error,
            size: 28,
          ),
        ),
      ),
      child: PressScale(
        onTap: onTap,
        child: Opacity(
          opacity: dimmed ? 0.62 : 1,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colors.border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBadge(context, state, hasPlaceName, hasDescription, isNear),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reminder.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.appTypography.titleMedium,
                          ),
                          if (hasDescription)
                            Text(
                              reminder.description!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.appTypography.bodySmall.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          const SizedBox(height: 2),
                          _PlaceLine(reminder: reminder, hasPlaceName: hasPlaceName),
                        ],
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 10),
                      trailing,
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 26,
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.centerLeft,
                            maxWidth: double.infinity,
                            maxHeight: 26,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: _buildChips(context, state, now),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (state != _CardState.completed) ...[
                      const SizedBox(width: 10),
                      _CardSwitch(
                        value: reminder.isEnabled,
                        onChanged: onToggle,
                        label: '${reminder.title} reminder',
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double? get _distanceMeters {
    final position = currentPosition;
    if (position == null) return null;
    return Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      reminder.latitude,
      reminder.longitude,
    );
  }

  Widget _buildBadge(
    BuildContext context,
    _CardState state,
    bool hasPlaceName,
    bool hasDescription,
    bool isNear,
  ) {
    final badge = _IconBadge(
      style: _iconStyle(context, state, hasPlaceName, hasDescription),
      wiggle: state == _CardState.triggered,
    );
    if (!isNear) return badge;
    return PulseGlow(
      color: context.appColors.secondary,
      radius: 22,
      child: badge,
    );
  }

  /// Right side of the top row: the arrival pill while triggered, otherwise
  /// the live distance from the device position.
  Widget? _buildTrailing(BuildContext context, _CardState state) {
    final colors = context.appColors;
    final typography = context.appTypography;

    if (state == _CardState.triggered) {
      return Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Text(
          'Arrived',
          style: typography.labelMedium.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
            color: colors.white,
          ),
        ),
      );
    }
    final meters = _distanceMeters;
    if (state == _CardState.completed || meters == null) {
      return null;
    }
    final distance = _distanceLabel(meters);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: distance.value),
          TextSpan(
            text: distance.unit,
            style: typography.bodySmall.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.textTertiary,
            ),
          ),
        ],
      ),
      style: typography.headlineSmall.copyWith(
        fontSize: 25,
        height: 1.04,
        color: colors.textPrimary,
      ),
    );
  }

  List<Widget> _buildChips(BuildContext context, _CardState state, DateTime now) {
    final colors = context.appColors;
    final chips = <Widget>[
      _Chip(
        glyph: _Glyph.target,
        label: _radiusLabel(reminder.radiusMeters),
        background: colors.primary100,
        foreground: colors.textSecondary,
      ),
    ];

    switch (state) {
      case _CardState.active:
        final base = reminder.lastTriggeredAt;
        final label = base != null
            ? _relativeTime(base, now)
            : 'New ${_relativeTime(reminder.createdAt, now)}';
        chips.add(_Chip(
          glyph: _Glyph.clock,
          label: label,
          background: colors.primary100,
          foreground: colors.textSecondary,
        ));
      case _CardState.snoozed:
        final until = reminder.snoozedUntil;
        if (until != null) {
          chips.add(_Chip(
            glyph: _Glyph.clock,
            label: 'Until ${DateFormat('h:mm a').format(until)}',
            background: colors.secondary100,
            foreground: colors.brown,
          ));
        }
      case _CardState.triggered:
        final rang = reminder.lastTriggeredAt ?? reminder.triggeredAt;
        if (rang != null) {
          chips.add(_Chip(
            glyph: _Glyph.bell,
            label: 'Rang ${DateFormat('h:mm a').format(rang)}',
            // No exact design token for this wash; primary100 is the closest.
            background: colors.primary100,
            foreground: colors.primary,
          ));
        }
      case _CardState.disabled:
        chips.add(_Chip(
          glyph: _Glyph.pause,
          label: 'Disabled',
          background: colors.primary100,
          foreground: colors.textSecondary,
        ));
      case _CardState.completed:
        final done =
            reminder.completedAt ?? reminder.updatedAt ?? reminder.createdAt;
        chips.add(_Chip(
          glyph: _Glyph.check,
          label: 'Done ${DateFormat('d MMM').format(done)}',
          background: colors.successLight,
          foreground: colors.success,
        ));
    }

    return [
      for (var i = 0; i < chips.length; i++) ...[
        if (i > 0) const SizedBox(width: 5),
        chips[i],
      ],
    ];
  }

  _IconStyle _iconStyle(
    BuildContext context,
    _CardState state,
    bool hasPlaceName,
    bool hasDescription,
  ) {
    final colors = context.appColors;
    switch (state) {
      case _CardState.triggered:
        return _IconStyle(
          background: colors.primary,
          foreground: colors.white,
          glyph: _Glyph.bell,
        );
      case _CardState.snoozed:
        return _IconStyle(
          background: colors.secondary100,
          foreground: colors.textPrimary,
          glyph: _Glyph.fastForward,
        );
      case _CardState.disabled:
        return _IconStyle(
          background: colors.primary100,
          foreground: colors.textTertiary,
          glyph: _Glyph.pause,
        );
      case _CardState.completed:
        return _IconStyle(
          background: colors.successLight,
          foreground: colors.success,
          glyph: _Glyph.check,
        );
      case _CardState.active:
        if (!hasPlaceName) {
          return _IconStyle(
            background: colors.farTint,
            foreground: colors.textPrimary,
            glyph: _Glyph.pin,
          );
        }
        return _IconStyle(
          background: hasDescription ? colors.nearTint : colors.successLight,
          foreground: colors.textPrimary,
          glyph: _Glyph.pin,
        );
    }
  }

  static ({String value, String unit}) _distanceLabel(double meters) {
    if (meters < 1000) {
      return (value: '${meters.round()}', unit: ' m');
    }
    final km = meters / 1000;
    final value = km < 100 ? _trimDecimal(km) : km.round().toString();
    return (value: value, unit: ' km');
  }

  static String _radiusLabel(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${_trimDecimal(meters / 1000)} km';
  }

  /// One decimal place, without a trailing ".0".
  static String _trimDecimal(double value) {
    final text = value.toStringAsFixed(1);
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }

  static String _relativeTime(DateTime time, DateTime now) {
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(time.year, time.month, time.day);
    final days = today.difference(day).inDays;
    if (days == 0) return '${diff.inHours}h ago';
    if (days == 1) return 'Yesterday';
    if (days < 7) return '${days}d ago';
    return DateFormat('d MMM').format(time);
  }
}

/// Location line: a pin, then the place name and address, or the
/// coordinates when the reminder has no place name.
class _PlaceLine extends StatelessWidget {
  final ReminderEntity reminder;
  final bool hasPlaceName;

  const _PlaceLine({required this.reminder, required this.hasPlaceName});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final baseStyle = context.appTypography.bodySmall;
    final boldStyle = baseStyle.copyWith(
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    final address = (reminder.locationAddress ?? '').trim();

    final InlineSpan content;
    if (hasPlaceName) {
      content = TextSpan(
        children: [
          TextSpan(text: reminder.locationName!.trim(), style: boldStyle),
          if (address.isNotEmpty) TextSpan(text: ' · $address'),
        ],
      );
    } else {
      content = TextSpan(
        text:
            '${reminder.latitude.toStringAsFixed(4)}, ${reminder.longitude.toStringAsFixed(4)}',
        style: boldStyle,
      );
    }

    return Row(
      children: [
        SvgPicture.string(
          _svgIcon(_Glyph.pin, color: colors.textTertiary, stroke: 2.2),
          width: 13,
          height: 13,
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text.rich(
            content,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: baseStyle,
          ),
        ),
      ],
    );
  }
}

class _IconStyle {
  final Color background;
  final Color foreground;
  final String glyph;

  const _IconStyle({
    required this.background,
    required this.foreground,
    required this.glyph,
  });
}

class _IconBadge extends StatelessWidget {
  final _IconStyle style;

  /// Rocks the glyph like the design's bell on a triggered reminder.
  final bool wiggle;

  const _IconBadge({required this.style, this.wiggle = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(22),
      ),
      child: wiggle
          ? WiggleIcon(
              child: SvgPicture.string(
                _svgIcon(style.glyph, color: style.foreground, stroke: 2.2),
                width: 22,
                height: 22,
              ),
            )
          : SvgPicture.string(
              _svgIcon(style.glyph, color: style.foreground, stroke: 2.2),
              width: 22,
              height: 22,
            ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String glyph;
  final String label;
  final Color background;
  final Color foreground;

  const _Chip({
    required this.glyph,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.fromLTRB(7, 0, 8, 0),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.string(
            _svgIcon(glyph, color: foreground, stroke: 2.3),
            width: 13,
            height: 13,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            maxLines: 1,
            style: context.appTypography.labelMedium.copyWith(
              fontSize: 11.5,
              letterSpacing: 0,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill switch matching the design: 42 x 26 track, 20 px knob.
class _CardSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;

  const _CardSwitch({
    required this.value,
    required this.onChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: label,
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: designSpring,
          width: 42,
          height: 26,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? colors.primary : colors.inActiveStatus,
            borderRadius: BorderRadius.circular(13),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 280),
            curve: designSpring,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class _Glyph {
  static const pin =
      '<path d="M12 21s-7-6.2-7-11a7 7 0 0114 0c0 4.8-7 11-7 11z"/><circle cx="12" cy="10" r="2.4"/>';
  static const target =
      '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/>';
  static const clock = '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>';
  static const bell =
      '<path d="M6 17h12l-1.6-2.2V10a4.4 4.4 0 00-8.8 0v4.8L6 17z"/><path d="M10 20a2 2 0 004 0"/>';
  static const fastForward = '<path d="M5 6h6l-6 7h6M14 12h5l-5 6h5"/>';
  static const check = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';
  static const pause = '<path d="M8 5v14M16 5v14"/>';
}

String _svgIcon(String body, {required Color color, required double stroke}) {
  final hex = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  return '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="$hex" stroke-width="$stroke" stroke-linecap="round" stroke-linejoin="round">$body</svg>';
}
