import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../shell_tab_provider.dart';
import 'mic_button.dart';

/// Bottom bar: home, raised mic in the middle, reports.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.current,
    required this.onSelect,
    required this.onMic,
  });

  final ShellTab current;
  final ValueChanged<ShellTab> onSelect;
  final VoidCallback onMic;

  static const double _barHeight = 72;
  static const double _micLift = 26;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return SizedBox(
      height: _barHeight + _micLift + bottomInset,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            height: _barHeight + bottomInset,
            padding: EdgeInsets.only(bottom: bottomInset),
            decoration: const BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadii.large),
              ),
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _NavItem(
                    label: 'الرئيسية',
                    icon: Icons.home_outlined,
                    selected: current == ShellTab.home,
                    onTap: () => onSelect(ShellTab.home),
                  ),
                ),
                const SizedBox(width: 96),
                Expanded(
                  child: _NavItem(
                    label: 'التقارير',
                    icon: Icons.insert_chart_outlined_rounded,
                    selected: current == ShellTab.reports,
                    onTap: () => onSelect(ShellTab.reports),
                  ),
                ),
              ],
            ),
          ),
          Positioned(top: 0, child: MicButton(onPressed: onMic)),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.green : AppColors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.small),
        child: SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
