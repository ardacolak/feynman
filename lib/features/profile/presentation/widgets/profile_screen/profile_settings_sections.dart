part of '../../screens/profile_screen.dart';

class _ProfileSettingsList extends StatelessWidget {
  final bool signedIn;
  final VoidCallback onAccountStatusTap;
  final VoidCallback onVersionTap;
  final VoidCallback onGoalsStreakTap;
  final VoidCallback onProgressTap;
  final VoidCallback onRateTap;
  final VoidCallback onShareTap;
  final VoidCallback onChangeLanguageTap;
  final VoidCallback onHelpTap;
  final VoidCallback onPrivacyTap;
  final VoidCallback onTermsTap;
  final VoidCallback? onLogoutTap;
  final VoidCallback onDeleteAccountTap;

  const _ProfileSettingsList({
    required this.signedIn,
    required this.onAccountStatusTap,
    required this.onVersionTap,
    required this.onGoalsStreakTap,
    required this.onProgressTap,
    required this.onRateTap,
    required this.onShareTap,
    required this.onChangeLanguageTap,
    required this.onHelpTap,
    required this.onPrivacyTap,
    required this.onTermsTap,
    required this.onLogoutTap,
    required this.onDeleteAccountTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.of(context, 'settings'),
          style: const TextStyle(
            fontSize: 56 * 0.66,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0D0F16),
            height: 1.02,
          ),
        ),
        const SizedBox(height: 8),
        const Divider(
          height: 1,
          thickness: 1,
          color: Color(0xFFE3E5EB),
        ),
        const SizedBox(height: 14),
        _ProfileSectionGroup(
          rows: [
            _ProfileSettingRow(
              rowKey: const Key('accountStatusRow'),
              icon: Icons.auto_fix_high_rounded,
              iconColor: const Color(0xFF6B707D),
              title: context.l10n.accountStatus,
              trailingText:
                  signedIn ? context.l10n.connected : context.l10n.free,
              onTap: onAccountStatusTap,
            ),
            FutureBuilder<AppVersionInfo>(
              future: AppVersionInfo.load(),
              builder: (context, snapshot) {
                final version = snapshot.data?.versionLabel ?? '-';
                return _ProfileSettingRow(
                  rowKey: const Key('versionRow'),
                  icon: Icons.inventory_2_rounded,
                  iconColor: const Color(0xFF6B707D),
                  title: context.l10n.version,
                  trailingText: version,
                  onTap: onVersionTap,
                );
              },
            ),
            if (kDebugMode)
              Builder(
                builder: (context) {
                  final aiProvider = Provider.of<AiProvider?>(
                    context,
                    listen: false,
                  );
                  return _ProfileSettingRow(
                    rowKey: const Key('aiStatusRow'),
                    icon: Icons.auto_awesome_rounded,
                    iconColor: const Color(0xFF6B707D),
                    title: 'AI status',
                    trailingText: aiProvider?.statusLabel ?? 'Unavailable',
                  );
                },
              ),
            _ProfileSettingRow(
              rowKey: const Key('goalsStreakRow'),
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFFF8D4D),
              title: context.l10n.goalsAndStreak,
              showChevron: true,
              onTap: onGoalsStreakTap,
            ),
            _ProfileSettingRow(
              rowKey: const Key('progressRow'),
              icon: Icons.bar_chart_rounded,
              iconColor: const Color(0xFF5E76F2),
              title: context.l10n.progressTitle,
              showChevron: true,
              onTap: onProgressTap,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ProfileSectionGroup(
          rows: [
            _ProfileSettingRow(
              rowKey: const Key('rateRow'),
              icon: Icons.star_rounded,
              iconColor: const Color(0xFFF5BE1C),
              title: context.l10n.rateFeynmanAi,
              showChevron: true,
              onTap: onRateTap,
            ),
            _ProfileSettingRow(
              rowKey: const Key('shareRow'),
              icon: Icons.send_rounded,
              iconColor: const Color(0xFF58A3FF),
              title: context.l10n.shareFeynmanAi,
              showChevron: true,
              onTap: onShareTap,
            ),
            _ProfileSettingRow(
              rowKey: const Key('changeLanguageRow'),
              icon: Icons.translate_rounded,
              iconColor: const Color(0xFFF29633),
              title: context.l10n.changeLanguage,
              showChevron: true,
              onTap: onChangeLanguageTap,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ProfileSectionGroup(
          rows: [
            _ProfileSettingRow(
              rowKey: const Key('helpRow'),
              icon: Icons.support_rounded,
              iconColor: const Color(0xFFF29633),
              title: context.l10n.getHelp,
              showChevron: true,
              onTap: onHelpTap,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ProfileSectionGroup(
          rows: [
            _ProfileSettingRow(
              rowKey: const Key('privacyRow'),
              icon: Icons.privacy_tip_rounded,
              iconColor: const Color(0xFF727887),
              title: context.l10n.privacyPolicy,
              showChevron: true,
              onTap: onPrivacyTap,
            ),
            _ProfileSettingRow(
              rowKey: const Key('termsRow'),
              icon: Icons.menu_book_rounded,
              iconColor: const Color(0xFF727887),
              title: context.l10n.termsOfService,
              showChevron: true,
              onTap: onTermsTap,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ProfileSectionGroup(
          rows: [
            _ProfileSettingRow(
              rowKey: const Key('logoutRow'),
              icon: Icons.logout_rounded,
              iconColor: const Color(0xFFEE8083),
              title: context.l10n.logout,
              showChevron: true,
              titleColor: const Color(0xFFE46E73),
              trailingColor: const Color(0xFFF0A8AB),
              tileColor: const Color(0xFFFFF7F7),
              onTap: onLogoutTap,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.superDangerZone,
          style: const TextStyle(
            fontSize: 19 * 0.75,
            color: Color(0xFFD84E56),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        _ProfileSectionGroup(
          rows: [
            _ProfileSettingRow(
              rowKey: const Key('deleteAccountRow'),
              icon: Icons.warning_amber_rounded,
              iconColor: const Color(0xFFEF7E84),
              title: context.l10n.deleteAccount,
              showChevron: true,
              titleColor: const Color(0xFFE1656D),
              trailingColor: const Color(0xFFF0A0A6),
              tileColor: const Color(0xFFFFF3F4),
              onTap: onDeleteAccountTap,
            ),
          ],
        ),
      ],
    );
  }
}
