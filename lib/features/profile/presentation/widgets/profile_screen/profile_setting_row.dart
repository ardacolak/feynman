part of '../../screens/profile_screen.dart';

class _ProfileSectionGroup extends StatelessWidget {
  final List<Widget> rows;

  const _ProfileSectionGroup({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6E6EA)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1)
              const Divider(height: 1, thickness: 1, color: Color(0xFFEDEEF1)),
          ],
        ],
      ),
    );
  }
}

class _ProfileSettingRow extends StatelessWidget {
  final Key? rowKey;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? trailingText;
  final bool showChevron;
  final Color titleColor;
  final Color? trailingColor;
  final Color? tileColor;
  final VoidCallback? onTap;

  const _ProfileSettingRow({
    this.rowKey,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.trailingText,
    this.showChevron = false,
    this.titleColor = const Color(0xFF121420),
    this.trailingColor,
    this.tileColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      key: rowKey,
      color: tileColor ?? Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              if (icon == Icons.local_fire_department_rounded)
                AnimatedFireIcon(
                  size: 27,
                  fallback: Icon(
                    icon,
                    color: iconColor,
                    size: 27,
                  ),
                )
              else
                Icon(icon, color: iconColor, size: 27),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 26 * 0.56,
                    color: titleColor,
                    fontWeight: FontWeight.w600,
                    height: 1.04,
                  ),
                ),
              ),
              if (trailingText != null)
                Text(
                  trailingText!,
                  style: TextStyle(
                    fontSize: 26 * 0.56,
                    color: trailingColor ?? const Color(0xFF10121A),
                    fontWeight: FontWeight.w600,
                    height: 1.04,
                  ),
                ),
              if (showChevron) ...[
                const SizedBox(width: 10),
                Icon(
                  Icons.chevron_right_rounded,
                  color: (trailingColor ?? const Color(0xFF838896)),
                  size: 30,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
