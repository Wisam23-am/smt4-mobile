import 'package:flutter/material.dart';

class NoteFormWidget extends StatelessWidget {
  final bool isImportant;
  final int number;
  final String title;
  final String description;
  final ValueChanged<bool> onChangeIsImportant;
  final ValueChanged<int> onChangeNumber;
  final ValueChanged<String> onChangeTitle;
  final ValueChanged<String> onChangeDescription;

  const NoteFormWidget({
    super.key,
    required this.isImportant,
    required this.number,
    required this.title,
    required this.description,
    required this.onChangeIsImportant,
    required this.onChangeNumber,
    required this.onChangeTitle,
    required this.onChangeDescription
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            Row(
              children: [
                Switch(
                  value: isImportant, 
                  onChanged: onChangeIsImportant,
                  activeColor: const Color(0xFF3F72AF),
                  inactiveThumbColor: const Color(0xFF112D4E).withOpacity(0.3),
                ),
                const SizedBox(width: 16),
                Expanded(child: buildColorPicker()),
              ],
            ),
            const SizedBox(height: 16),
            buildTitleField(),
            const SizedBox(height: 16),
            buildDescriptionField(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget buildTitleField() {
    return TextFormField(
      maxLines: null,
      initialValue: title,
      style: const TextStyle(
        color: Color(0xFF112D4E),
        fontWeight: FontWeight.bold,
        fontSize: 32,
        height: 1.2,
      ),
      decoration: InputDecoration(
        border: InputBorder.none,
        hintText: "Title...",
        hintStyle: TextStyle(color: const Color(0xFF112D4E).withOpacity(0.3))
      ),
      validator: (title) {
        return title != null && title.isEmpty ? 'The title cannot be empty' : null;
      },
      onChanged: onChangeTitle,
    );
  }

  Widget buildDescriptionField() {
    return TextFormField(
      maxLines: null,
      initialValue: description,
      style: const TextStyle(
        color: Color(0xFF112D4E),
        fontSize: 18,
        height: 1.6,
      ),
      decoration: InputDecoration(
        border: InputBorder.none,
        hintText: "Start typing your notes here...",
        hintStyle: TextStyle(color: const Color(0xFF112D4E).withOpacity(0.3))
      ),
      validator: (desc) {
        return desc != null && desc.isEmpty ? 'The desc cannot be empty' : null;
      },
      onChanged: onChangeDescription,
    );
  }

  Widget buildColorPicker() {
    final List<Color> cardColors = [
      Colors.white,
      const Color(0xFFF0F4F8),
      const Color(0xFFD6E4F0),
      const Color(0xFFE2E8F0),
      const Color(0xFFEFE6DE),
      const Color(0xFFBCCEE0),
    ];

    return SizedBox(
      height: 48,
      child: Center(
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          shrinkWrap: true,
          itemCount: cardColors.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final isSelected = number == index;
            return GestureDetector(
              onTap: () => onChangeNumber(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: isSelected ? 40 : 32,
                height: isSelected ? 40 : 32,
                decoration: BoxDecoration(
                  color: cardColors[index],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? const Color(0xFF112D4E) : const Color(0xFF112D4E).withOpacity(0.2),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: const Color(0xFF112D4E).withOpacity(0.3), blurRadius: 8, spreadRadius: 1)]
                      : [],
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Color(0xFF112D4E), size: 20)
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }
}
