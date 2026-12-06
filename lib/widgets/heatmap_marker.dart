import 'package:flutter/material.dart';
import '../config/colors.dart';

class HeatmapMarker extends StatefulWidget {
  final bool isSelected;
  final VoidCallback onTap;
  final String type;

  const HeatmapMarker({
    super.key,
    this.isSelected = false,
    required this.onTap,
    required this.type,
  });

  @override
  State<HeatmapMarker> createState() => _HeatmapMarkerState();
}

class _HeatmapMarkerState extends State<HeatmapMarker> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color color = widget.type == 'bin' ? AppColors.primary : AppColors.accent;
    
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: widget.isSelected ? _pulseAnimation.value : 1.0,
            child: child,
          );
        },
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            widget.type == 'bin' ? Icons.delete_outline : Icons.recycling,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
    );
  }
}
