import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_sheet.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_enums.dart';

enum _SortField { name, distance, created, updated }

/// Opens the sort sheet. [onApply] gets the chosen [SortOption].
Future<void> showSortSheet(
  BuildContext context, {
  required SortOption current,
  required ValueChanged<SortOption> onApply,
}) {
  return showAppSheet<void>(
    context,
    height: 486,
    builder: (sheetContext) => _SortSheet(
      current: current,
      onApply: (option) {
        Navigator.of(sheetContext).pop();
        onApply(option);
      },
    ),
  );
}

bool _isAscending(SortOption option) => const {
  SortOption.nameAZ,
  SortOption.distanceNearest,
  SortOption.oldestCreated,
  SortOption.oldestUpdated,
}.contains(option);

/// Header line for the list, for example "Sorted by distance · nearest first".
String sortSummary(SortOption option) {
  final field = _fieldOf(option);
  final name = switch (field) {
    _SortField.name => 'name',
    _SortField.distance => 'distance',
    _SortField.created => 'date created',
    _SortField.updated => 'date updated',
  };
  return 'Sorted by $name · ${_subtitle(field, _isAscending(option)).toLowerCase()}';
}

_SortField _fieldOf(SortOption option) {
  switch (option) {
    case SortOption.nameAZ:
    case SortOption.nameZA:
      return _SortField.name;
    case SortOption.recentlyCreated:
    case SortOption.oldestCreated:
      return _SortField.created;
    case SortOption.recentlyUpdated:
    case SortOption.oldestUpdated:
      return _SortField.updated;
    case SortOption.distanceNearest:
    case SortOption.distanceFarthest:
    case SortOption.activeFirst:
    case SortOption.snoozedFirst:
      // Not offered by this sheet. Distance is the screen's default.
      return _SortField.distance;
  }
}

/// Ascending is the first sense of each field: A to Z, nearest, oldest,
/// least recently changed. Descending is the reverse.
SortOption _optionFor(_SortField field, bool ascending) {
  switch (field) {
    case _SortField.name:
      return ascending ? SortOption.nameAZ : SortOption.nameZA;
    case _SortField.distance:
      return ascending
          ? SortOption.distanceNearest
          : SortOption.distanceFarthest;
    case _SortField.created:
      return ascending ? SortOption.oldestCreated : SortOption.recentlyCreated;
    case _SortField.updated:
      return ascending ? SortOption.oldestUpdated : SortOption.recentlyUpdated;
  }
}

String _subtitle(_SortField field, bool ascending) {
  switch (field) {
    case _SortField.name:
      return ascending ? 'A to Z' : 'Z to A';
    case _SortField.distance:
      return ascending ? 'Nearest first' : 'Farthest first';
    case _SortField.created:
      return ascending ? 'Oldest first' : 'Newest first';
    case _SortField.updated:
      return ascending
          ? 'Least recently changed first'
          : 'Recently changed first';
  }
}

class _SortSheet extends StatefulWidget {
  final SortOption current;
  final ValueChanged<SortOption> onApply;

  const _SortSheet({required this.current, required this.onApply});

  @override
  State<_SortSheet> createState() => _SortSheetState();
}

class _SortSheetState extends State<_SortSheet> {
  late _SortField _field;
  late bool _ascending;

  @override
  void initState() {
    super.initState();
    _field = _fieldOf(widget.current);
    _ascending = _isAscending(widget.current);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    const rows = <(_SortField, String, String)>[
      (_SortField.name, 'Name', 'M5 19l5-14 5 14M7 14h6M18 6v12M18 6l-2 2'),
      (
        _SortField.distance,
        'Distance',
        'M12 21s-7-6.2-7-11a7 7 0 0114 0c0 4.8-7 11-7 11z',
      ),
      (
        _SortField.created,
        'Date created',
        'M3 5h18v15H3zM3 10h18M8 3v4M16 3v4',
      ),
      (
        _SortField.updated,
        'Date updated',
        'M4 20l4-1 11-11a2.1 2.1 0 00-3-3L5 16l-1 4z',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        Text(
          'Sort reminders',
          style: typography.headlineSmall.copyWith(
            fontSize: 24,
            height: 28 / 24,
            letterSpacing: -0.48,
          ),
        ),
        const SizedBox(height: 12),
        for (final (field, label, glyph) in rows) ...[
          _SortRow(
            label: label,
            subtitle: _subtitle(field, _ascending),
            glyph: glyph,
            selected: field == _field,
            onTap: () => setState(() => _field = field),
          ),
          const SizedBox(height: 2),
        ],
        const SizedBox(height: 14),
        Container(
          height: 48,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: colors.primary100,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              _Segment(
                label: 'Ascending',
                selected: _ascending,
                onTap: () => setState(() => _ascending = true),
              ),
              _Segment(
                label: 'Descending',
                selected: !_ascending,
                onTap: () => setState(() => _ascending = false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PressScale(
          scale: 0.95,
          onTap: () => widget.onApply(_optionFor(_field, _ascending)),
          child: Container(
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(29),
            ),
            child: Text(
              'Apply',
              style: typography.titleMedium.copyWith(
                fontSize: 17,
                color: colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SortRow extends StatelessWidget {
  final String label;
  final String subtitle;
  final String glyph;
  final bool selected;
  final VoidCallback onTap;

  const _SortRow({
    required this.label,
    required this.subtitle,
    required this.glyph,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return PressScale(
      scale: 0.95,
      onTap: onTap,
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? colors.primary100 : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: .center,
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? colors.card : colors.primary100,
                shape: BoxShape.circle,
              ),
              child: AppSvgIcon(
                body: '<path d="$glyph"/>',
                color: colors.textPrimary,
                size: 19,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: .center,
                children: [
                  Text(
                    label,
                    style: typography.titleMedium.copyWith(
                      fontSize: 16,
                      height: 20 / 16,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: typography.bodySmall.copyWith(height: 17 / 13),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? colors.primary : Colors.transparent,
                shape: BoxShape.circle,
                border: selected
                    ? null
                    : Border.all(color: colors.borderLight, width: 2),
              ),
              child: selected
                  ? AppSvgIcon(
                      body: '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
                      color: colors.white,
                      size: 13,
                      stroke: 3.4,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Expanded(
      child: PressScale(
        scale: 0.95,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: typography.labelLarge.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: selected ? colors.white : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
