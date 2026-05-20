/// Coloured badge chip mapping each [BookingStatus] to a label and colour.
///
/// Requirements: 6.1, 7.1
library booking_status_badge;

import 'package:flutter/material.dart';

import '../../../models/enums.dart';

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({required this.status, super.key});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _labelAndColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  (String, Color) _labelAndColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return ('Pending', Colors.orange);
      case BookingStatus.accepted:
        return ('Accepted', Colors.blue);
      case BookingStatus.inProgress:
        return ('In Progress', Colors.purple);
      case BookingStatus.completed:
        return ('Completed', Colors.green);
      case BookingStatus.cancelled:
        return ('Cancelled', Colors.red);
    }
  }
}
