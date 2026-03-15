import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppColors.backgroundStart,
    body: Center(
      child: Text('Profile', style: TextStyle(color: AppColors.textPrimary)),
    ),
  );
}
