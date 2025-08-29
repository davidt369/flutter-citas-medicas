import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class SkeletonCardWidget extends StatefulWidget {
  const SkeletonCardWidget({super.key});

  @override
  State<SkeletonCardWidget> createState() => _SkeletonCardWidgetState();
}

class _SkeletonCardWidgetState extends State<SkeletonCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSkeletonBox(
                              width: 60.w,
                              height: 2.h,
                              opacity: _animation.value,
                              colorScheme: colorScheme,
                            ),
                            SizedBox(height: 1.h),
                            _buildSkeletonBox(
                              width: 40.w,
                              height: 1.5.h,
                              opacity: _animation.value,
                              colorScheme: colorScheme,
                            ),
                          ],
                        ),
                      ),
                      _buildSkeletonBox(
                        width: 20.w,
                        height: 3.h,
                        opacity: _animation.value,
                        colorScheme: colorScheme,
                        borderRadius: 16,
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      _buildSkeletonBox(
                        width: 4.w,
                        height: 4.w,
                        opacity: _animation.value,
                        colorScheme: colorScheme,
                        borderRadius: 2,
                      ),
                      SizedBox(width: 2.w),
                      _buildSkeletonBox(
                        width: 25.w,
                        height: 1.5.h,
                        opacity: _animation.value,
                        colorScheme: colorScheme,
                      ),
                      SizedBox(width: 4.w),
                      _buildSkeletonBox(
                        width: 4.w,
                        height: 4.w,
                        opacity: _animation.value,
                        colorScheme: colorScheme,
                        borderRadius: 2,
                      ),
                      SizedBox(width: 2.w),
                      _buildSkeletonBox(
                        width: 20.w,
                        height: 1.5.h,
                        opacity: _animation.value,
                        colorScheme: colorScheme,
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  _buildSkeletonBox(
                    width: 80.w,
                    height: 1.5.h,
                    opacity: _animation.value,
                    colorScheme: colorScheme,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSkeletonBox({
    required double width,
    required double height,
    required double opacity,
    required ColorScheme colorScheme,
    double borderRadius = 4,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colorScheme.onSurfaceVariant.withValues(alpha: opacity * 0.2),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
