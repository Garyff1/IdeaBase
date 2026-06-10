import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// 右下角悬浮的「+ 上传创意」FAB
/// 点击时旋转 45° 变为 X，展开更多操作
class AnimatedFab extends StatefulWidget {
  final VoidCallback onTap;

  const AnimatedFab({super.key, required this.onTap});

  @override
  State<AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<AnimatedFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotationAnim;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _rotationAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 展开的选项
        if (_isExpanded) ...[
          _buildOption(Icons.shuffle_rounded, '随机灵感', () {
            _toggle();
          }),
          const SizedBox(height: 12),
          _buildOption(Icons.photo_library_outlined, '批量上传', () {
            _toggle();
          }),
          const SizedBox(height: 12),
        ],
        // 主 FAB
        GestureDetector(
          onTap: _toggle,
          child: AnimatedBuilder(
            animation: _rotationAnim,
            builder: (context, _) {
              return Transform.rotate(
                angle: _rotationAnim.value * 0.7854, // 45° in radians
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    _isExpanded ? Icons.close_rounded : Icons.add_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.darkDivider, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.darkTextPrimary, size: 18),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: AppColors.darkTextPrimary,
            )),
          ],
        ),
      ),
    );
  }

  void _toggle() {
    setState(() => _isExpanded = !_isExpanded);
    if (_isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    widget.onTap();
  }
}
