// lib/presentation/widgets/priority_badge.dart

import 'package:flutter/material.dart';
import '../../domain/enums/priority.dart';

class PriorityBadge extends StatelessWidget {
  final Priority priority;
  final bool showLabel;

  const PriorityBadge({
    super.key,
    required this.priority,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getPriorityConfig(priority);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: config.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: config.color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: config.color,
              shape: BoxShape.circle,
            ),
          ),
          if (showLabel) ...[
            const SizedBox(width: 5),
            Text(
              config.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: config.color,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ],
      ),
    );
  }

  _PriorityConfig _getPriorityConfig(Priority priority) {
    switch (priority) {
      case Priority.high:
        return _PriorityConfig(
          label: 'Haute',
          color: const Color(0xFFE53935),
          icon: Icons.keyboard_double_arrow_up_rounded,
        );
      case Priority.normal:
        return _PriorityConfig(
          label: 'Normale',
          color: const Color(0xFFFB8C00),
          icon: Icons.remove_rounded,
        );
      case Priority.low:
        return _PriorityConfig(
          label: 'Basse',
          color: const Color(0xFF43A047),
          icon: Icons.keyboard_double_arrow_down_rounded,
        );
    }
  }
}

class _PriorityConfig {
  final String label;
  final Color color;
  final IconData icon;

  const _PriorityConfig({
    required this.label,
    required this.color,
    required this.icon,
  });
}