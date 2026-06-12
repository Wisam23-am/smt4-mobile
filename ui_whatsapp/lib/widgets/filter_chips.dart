import 'package:flutter/material.dart';

class FilterChips extends StatelessWidget {
  const FilterChips({super.key});

  Widget _buildChip(String label, bool isSelected) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xffd1f5d3), // Very light green
      backgroundColor: const Color(0xffF0F2F5), // Light grey
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xff075E54) : Colors.black87,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        fontSize: 15,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      showCheckmark: false,
      onSelected: (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          _buildChip("All", true),
          const SizedBox(width: 8),
          _buildChip("Unread", false),
          const SizedBox(width: 8),
          _buildChip("Groups", false),
        ],
      ),
    );
  }
}