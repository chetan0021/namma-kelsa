import 'package:flutter/material.dart';
import '../../../models/enums.dart';

/// Segmented control for selecting Worker or Customer role at registration.
class RoleSelector extends StatelessWidget {
  final UserRole selected;
  final ValueChanged<UserRole> onChanged;

  const RoleSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<UserRole>(
      segments: const [
        ButtonSegment(value: UserRole.worker, label: Text('Worker')),
        ButtonSegment(value: UserRole.customer, label: Text('Customer')),
      ],
      selected: {selected},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
