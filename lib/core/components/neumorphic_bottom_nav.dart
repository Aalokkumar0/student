import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/neumorphic_container.dart';

class NeumorphicBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;

  const NeumorphicBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      Icons.dashboard_rounded,
      Icons.check_circle_outline_rounded,
      Icons.attach_money_rounded,
      Icons.auto_awesome_rounded,
      Icons.person_outline_rounded,
    ];

    final labels = ['Home', 'Tasks', 'Wallet', 'AI', 'Profile'];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.backgroundEnd,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowDark,
            offset: Offset(0, -4),
            blurRadius: 20,
          ),
        ],
      ),
      padding: const EdgeInsets.only(bottom: 20, top: 16, left: 16, right: 16),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(items.length, (index) {
            final isSelected = index == selectedIndex;
            return GestureDetector(
              onTap: () => onDestinationSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NeumorphicContainer(
                          width: 50,
                          height: 50,
                          padding: const EdgeInsets.all(12),
                          color: isSelected
                              ? AppColors.primaryAccent
                              : AppColors.cardSurface,
                          isPressed:
                              !isSelected, // "Pressed" look for inactive items (inset), Elevated for active?
                          // actually neumorphic usually has pressed = active.
                          // Let's use: Active = Pressed (inset/glowing), Inactive = Flat/Elevated.
                          // Or: Active = Primary Color + Elevated, Inactive = Surface + Flat.
                          // Let's go with: Active = Primary Color (Elevated/Glow), Inactive = Surface (Flat/Pressed).
                          // We will override properties manualy for better control.
                          borderRadius: 15,
                          child: Icon(
                            items[index],
                            color: isSelected
                                ? AppColors.cardSurface
                                : AppColors.textSecondary,
                            size: 24,
                          ),
                        )
                        .animate(target: isSelected ? 1 : 0)
                        .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.1, 1.1),
                        ),
                    const SizedBox(height: 4),
                    Text(
                      labels[index],
                      style: TextStyle(
                        fontSize: 10,
                        color: isSelected
                            ? AppColors.primaryAccent
                            : AppColors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ).animate(target: isSelected ? 1 : 0).fadeIn(),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
