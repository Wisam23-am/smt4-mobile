import 'package:flutter/material.dart';

class WhatsAppSearchBar extends StatelessWidget {
  final ValueChanged<String>? onChanged;

  const WhatsAppSearchBar({super.key, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xffF0F2F5), // Standard WhatsApp grey
          borderRadius: BorderRadius.circular(30),
        ),
        child: TextField(
          onChanged: onChanged,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search, color: Colors.black54),
            hintText: "Ask Meta AI or Search",
            hintStyle: TextStyle(color: Colors.black54, fontSize: 16),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }
}