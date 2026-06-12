import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:note_app/models/note.dart';

class NoteCardWidget extends StatelessWidget {
  final Note note;
  final int index;

  const NoteCardWidget({super.key, required this.note, required this.index});

  @override
  Widget build(BuildContext context) {
    final time = DateFormat.yMMMd().format(note.createdTime);
    final minHeight = getMinHeight(index);

    final List<Color> cardColors = [
      Colors.white,
      const Color(0xFFF0F4F8), // Very soft blue-grey tint
      const Color(0xFFD6E4F0), // Pale blue
      const Color(0xFFE2E8F0), // Another soft slate tint
      const Color(0xFFEFE6DE), // Soft brown
      const Color(0xFFBCCEE0), // Soft primary
    ];
    final bgColor = cardColors[note.number % cardColors.length];

    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF112D4E).withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF112D4E).withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                time,
                style: TextStyle(color: const Color(0xFF112D4E).withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.w500),
              ),
              if (note.isImportant)
                const Icon(Icons.star_rounded, color: Color(0xFF3F72AF), size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            note.title,
            style: const TextStyle(
              color: Color(0xFF112D4E),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (note.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              note.description,
              style: TextStyle(
                color: const Color(0xFF112D4E).withOpacity(0.8),
                fontSize: 14,
              ),
              maxLines: 3,
              overflow: TextOverflow.fade,
            ),
          ]
        ],
      ),
    );
  }

  double getMinHeight(int index) {
    switch (index % 4) {
      case 0: return 120;
      case 1: return 180;
      case 2: return 180;
      case 3: return 120;
      default: return 120;
    }
  }
}

