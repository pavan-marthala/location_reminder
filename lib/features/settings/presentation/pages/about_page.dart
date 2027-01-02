import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_toast.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';
import 'package:reminders/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

/// Project repository. Source, issues and the licence all live here.
final _repoUri = Uri.parse('https://github.com/pavan-marthala/location_reminder');

/// Developer contact shown on the About page.
const _developerName = 'Pawan Kalyan';
const _developerEmail = 'mgpawank@gmail.com';

/// About the app: version, developer, project links, licences and privacy.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  /// The design staggers top-level blocks by 70ms, starting at 50ms.
  static Duration _stagger(int index) =>
      Duration(milliseconds: 50 + 70 * index);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SettingsBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            child: FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                final version = snapshot.data?.version ?? '1.0.0';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RevealIn(
                      delay: _stagger(0),
                      child: const SettingsPageHeader(title: 'About'),
                    ),
                    const SizedBox(height: 18),
                    RevealIn(
                      delay: _stagger(1),
                      child: _HeroCard(version: version),
                    ),
                    const SizedBox(height: 22),
                    RevealIn(
                      delay: _stagger(2),
                      child: const SettingsSectionLabel('Built by'),
                    ),
                    RevealIn(
                      delay: _stagger(2),
                      child: _DeveloperCard(
                        onTap: () => _open(
                          context,
                          Uri(scheme: 'mailto', path: _developerEmail),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    RevealIn(
                      delay: _stagger(3),
                      child: const SettingsSectionLabel('Project'),
                    ),
                    RevealIn(
                      delay: _stagger(3),
                      child: SettingsCard(
                        child: Column(
                          children: [
                            SettingsRow(
                              leading: _linkIcon(context, AppIconPaths.externalLink),
                              title: 'Source code',
                              subtitle: 'View on GitHub',
                              trailing: _chevron(context),
                              onTap: () => _open(context, _repoUri),
                            ),
                            SettingsRow(
                              leading: _linkIcon(context, AppIconPaths.bug),
                              title: 'Report an issue or contribute',
                              subtitle: 'Help improve the app',
                              trailing: _chevron(context),
                              onTap: () => _open(
                                context,
                                _repoUri.replace(path: '${_repoUri.path}/issues'),
                              ),
                            ),
                            SettingsRow(
                              leading: _linkIcon(context, AppIconPaths.document),
                              title: 'Open source licenses',
                              subtitle: 'Libraries this app is built with',
                              showDivider: false,
                              trailing: _chevron(context),
                              onTap: () => showLicensePage(
                                context: context,
                                applicationName: 'Location Reminder',
                                applicationVersion: version,
                                applicationLegalese:
                                    'Location Reminder is licensed under the '
                                    'Apache License, Version 2.0.',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    RevealIn(
                      delay: _stagger(4),
                      child: const SettingsSectionLabel('Legal'),
                    ),
                    RevealIn(
                      delay: _stagger(4),
                      child: SettingsCard(
                        child: SettingsRow(
                          leading: _linkIcon(context, AppIconPaths.shield),
                          title: 'Privacy policy',
                          subtitle: 'How your data is handled',
                          showDivider: false,
                          trailing: _chevron(context),
                          onTap: () => showInfoToast(
                            message: 'The privacy policy is not available yet.',
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  static Widget _linkIcon(BuildContext context, String icon) {
    final colors = context.appColors;
    return SettingsIconCircle(
      icon: icon,
      background: colors.primary100,
      color: colors.primary,
      size: 42,
    );
  }

  static Widget _chevron(BuildContext context) {
    return AppSvgIcon(
      body: AppIconPaths.chevronRight,
      color: context.appColors.textTertiary,
      size: 20,
    );
  }

  /// Opens [uri] in an external app. Shows a toast if nothing can handle it.
  static Future<void> _open(BuildContext context, Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        showErrorToast(message: 'No app can open this link.');
      }
    } catch (error) {
      log('Could not open $uri: $error');
      if (context.mounted) {
        showErrorToast(message: 'No app can open this link.');
      }
    }
  }
}

class _HeroCard extends StatelessWidget {
  final String version;

  const _HeroCard({required this.version});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 212,
        width: double.infinity,
        color: colors.primary,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _HeroRingsPainter(color: colors.white)),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: colors.secondary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: AppSvgIcon(
                      body: AppIconPaths.mapPin,
                      color: colors.textPrimary,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Location Reminder',
                    style: typography.displaySmall.copyWith(
                      fontSize: 26,
                      height: 30 / 26,
                      fontWeight: FontWeight.w700,
                      color: colors.background,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version $version',
                    style: typography.bodySmall.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: colors.background.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: colors.successLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppSvgIcon(
                          body: AppIconPaths.code,
                          color: colors.success,
                          size: 15,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Free & open source',
                          style: typography.bodySmall.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: colors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  final VoidCallback onTap;

  const _DeveloperCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SettingsCard(
      child: SettingsRow(
        leading: SettingsIconCircle(
          icon: AppIconPaths.person,
          background: colors.primary100,
          color: colors.primary,
          size: 48,
          iconSize: 24,
        ),
        title: _developerName,
        subtitle: 'Developer and maintainer · $_developerEmail',
        showDivider: false,
        onTap: onTap,
      ),
    );
  }
}

/// Concentric rings in the hero card's top-right, as in the design.
class _HeroRingsPainter extends CustomPainter {
  final Color color;

  const _HeroRingsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final centre = Offset(size.width * 0.49, 60);
    for (final r in [70.0, 110.0, 150.0]) {
      canvas.drawCircle(centre, r, paint);
    }
  }

  @override
  bool shouldRepaint(_HeroRingsPainter old) => old.color != color;
}
