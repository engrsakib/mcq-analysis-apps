import 'package:flutter/material.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';

class MoreGridTile extends StatelessWidget {
  const MoreGridTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconBackground = SColor.cardAccent,
  });

  final Widget icon;
  final String title;
  final VoidCallback onTap;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: SColor.borderColor.withValues(alpha: 0.6)),
            boxShadow: [
              BoxShadow(
                color: SColor.primary.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(child: icon),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: STextTheme.subHeadLine().copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SColor.textPrimary,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
