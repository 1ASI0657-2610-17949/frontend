import 'package:flutter/material.dart';

import '../models/matching_status.dart';

/// Small colored pill showing a [MatchingStatus].
class MatchingStatusChip extends StatelessWidget {
  const MatchingStatusChip({super.key, required this.status});

  final MatchingStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
