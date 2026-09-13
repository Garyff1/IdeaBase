import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

class AnimatedFab extends StatelessWidget {
  final VoidCallback onTap;

  const AnimatedFab({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'create_idea_fab',
      backgroundColor: AppColors.accent,
      elevation: 6,
      onPressed: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: const Icon(
        Icons.add_rounded,
        color: Colors.white,
        size: 30,
      ),
    );
  }
}
