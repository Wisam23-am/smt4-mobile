import 'package:flutter/material.dart';
import '../models/chat.dart';
import '../pages/chat_room_page.dart';

class ChatTile extends StatelessWidget {
  final ChatModel chat;

  const ChatTile({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatRoomPage(chat: chat),
          ),
        );
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Hero(
        tag: chat.avatar,
        child: CircleAvatar(
          radius: 25,
          backgroundImage: NetworkImage(chat.avatar),
        ),
      ),

      title: Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: Text(
          chat.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),

      subtitle: Text(
        chat.message,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.black54, fontSize: 14),
      ),

      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            chat.time,
            style: TextStyle(
              color: chat.unread > 0 ? const Color(0xff25D366) : Colors.black54,
              fontSize: 12,
              fontWeight: chat.unread > 0 ? FontWeight.bold : FontWeight.normal,
            ),
          ),

          const SizedBox(height: 6),

          if (chat.unread > 0)
            Container(
              alignment: Alignment.center,
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: Color(0xff25D366),
                shape: BoxShape.circle,
              ),
              child: Text(
                chat.unread.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }
}
