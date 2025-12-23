import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class SwipeButton extends StatefulWidget {
  final VoidCallback onSwipe;
  final String label;

  const SwipeButton({
    super.key,
    required this.onSwipe,
    required this.label,
  });

  @override
  State<SwipeButton> createState() => _SwipeButtonState();
}

class _SwipeButtonState extends State<SwipeButton> {
  double _dragValue = 0.0;
  bool _isSwiped = false;


  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Container(
          height: 60, // Slightly taller for better touch target
          width: width,
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
          ),
          child: Stack(
            children: [
              // Background Text
              Center(
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              // Drag Handle
              Positioned(
                left: _dragValue,
                top: 2,
                bottom: 2,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    if (_isSwiped) return;
                    setState(() {
                      _dragValue += details.delta.dx;
                      if (_dragValue < 0) _dragValue = 0;
                      if (_dragValue > width - 52) _dragValue = width - 52;
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    if (_isSwiped) return;
                    if (_dragValue > width * 0.7) {
                      // Trigger swipe
                      setState(() {
                        _dragValue = width - 52;
                        _isSwiped = true;
                      });
                      widget.onSwipe();
                    } else {
                      // Reset
                      setState(() {
                        _dragValue = 0;
                      });
                    }
                  },
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                    ),
                    child: const Icon(
                      Icons.arrow_forward,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
