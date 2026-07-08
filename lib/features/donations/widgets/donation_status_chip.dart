import 'package:flutter/material.dart';

import '../models/donation_status.dart';

/// Small colored pill showing a [DonationStatus].
class DonationStatusChip extends StatelessWidget {
  const DonationStatusChip({super.key, required this.status});

  final DonationStatus status;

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
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}
