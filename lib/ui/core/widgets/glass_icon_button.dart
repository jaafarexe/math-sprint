import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class SoftSquareButton extends StatelessWidget {
  const SoftSquareButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.iconColor,
    this.size = 42,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final button = Material(
      color: p.cardBg,
      borderRadius: BorderRadius.circular(13),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: p.cardBorder, width: 1),
            boxShadow: p.isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF0C4261).withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Icon(icon, size: 20, color: iconColor ?? p.accent),
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip, child: button);
    }
    return button;
  }
}

class SoftBackButton extends StatelessWidget {
  const SoftBackButton({super.key, required this.onTap, this.tooltip});

  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return SoftSquareButton(
      icon: isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
      onTap: onTap,
      tooltip: tooltip,
    );
  }
}
