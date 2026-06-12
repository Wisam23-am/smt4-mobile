import 'package:flutter/material.dart';
import '../models/chat.dart';
import '../widgets/chat_tile.dart';
import '../widgets/search_bar.dart';
import '../widgets/filter_chips.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    List<ChatModel> filteredChats = chats.where((chat) {
      return chat.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          chat.message.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    return Column(
      children: [
        WhatsAppSearchBar(
          onChanged: (value) {
            setState(() {
              searchQuery = value;
            });
          },
        ),

        const FilterChips(),

        Expanded(
          child: ListView.builder(
            itemCount: filteredChats.length,
            itemBuilder: (context, index) {
              return ChatTile(chat: filteredChats[index]);
            },
          ),
        )
      ],
    );
  }
}