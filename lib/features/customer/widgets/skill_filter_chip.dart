/// Horizontally scrollable skill filter chip row.
///
/// Single-select: only one [SkillCategory] can be active at a time.
/// The selected chip is highlighted using the theme's primary colour.
///
/// Requirements: 4.1
library skill_filter_chip;

import 'package:flutter/material.dart';

import '../../../models/enums.dart';

class SkillFilterChip extends StatelessWidget {
  const SkillFilterChip({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final SkillCategory? selected;
  final ValueChanged<SkillCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: SkillCategory.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final skill = SkillCategory.values[index];
          final isSelected = selected == skill;
          return FilterChip(
            label: Text(_skillLabel(skill)),
            selected: isSelected,
            onSelected: (_) => onSelected(skill),
            avatar: Icon(_skillIcon(skill), size: 16),
          );
        },
      ),
    );
  }

  String _skillLabel(SkillCategory skill) {
    switch (skill) {
      case SkillCategory.plumber:
        return 'Plumber';
      case SkillCategory.electrician:
        return 'Electrician';
      case SkillCategory.carpenter:
        return 'Carpenter';
      case SkillCategory.painter:
        return 'Painter';
      case SkillCategory.cleaner:
        return 'Cleaner';
      case SkillCategory.mason:
        return 'Mason';
      case SkillCategory.welder:
        return 'Welder';
      case SkillCategory.gardener:
        return 'Gardener';
    }
  }

  IconData _skillIcon(SkillCategory skill) {
    switch (skill) {
      case SkillCategory.plumber:
        return Icons.plumbing;
      case SkillCategory.electrician:
        return Icons.bolt;
      case SkillCategory.carpenter:
        return Icons.handyman;
      case SkillCategory.painter:
        return Icons.format_paint;
      case SkillCategory.cleaner:
        return Icons.cleaning_services;
      case SkillCategory.mason:
        return Icons.construction;
      case SkillCategory.welder:
        return Icons.local_fire_department;
      case SkillCategory.gardener:
        return Icons.yard;
    }
  }
}
