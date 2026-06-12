import 'package:flutter/material.dart';
import '../models/chat.dart';

class ChatRoomPage extends StatefulWidget {
  final ChatModel chat;

  const ChatRoomPage({super.key, required this.chat});

  @override
  State<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<ChatRoomPage> {
  final TextEditingController _msgController = TextEditingController();
  bool _isTyping = false;

  final List<MessageModel> _messages = [
    MessageModel(text: "Halo!", time: "10:00 AM", isSentByMe: false),
    MessageModel(text: "Hai, ada apa?", time: "10:05 AM", isSentByMe: true),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.chat.message.isNotEmpty) {
      _messages.add(
        MessageModel(
          text: widget.chat.message,
          time: widget.chat.time,
          isSentByMe: false,
        )
      );
    }
  }

  void _sendMessage() {
    if (_msgController.text.trim().isEmpty) return;
    
    setState(() {
      _messages.add(
        MessageModel(
          text: _msgController.text.trim(),
          time: "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} PM",
          isSentByMe: true,
        )
      );
      _msgController.clear();
      _isTyping = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffEFE7EE), // Background chat khas WA
      appBar: AppBar(
        leadingWidth: 72,
        titleSpacing: 0,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.arrow_back, size: 24),
              Hero(
                tag: widget.chat.avatar,
                child: CircleAvatar(
                  radius: 18,
                  backgroundImage: NetworkImage(widget.chat.avatar),
                ),
              ),
            ],
          ),
        ),
        title: InkWell(
          onTap: () {},
          child: Container(
            margin: const EdgeInsets.only(left: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.chat.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text(
                  "online",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.normal,
                  ),
                )
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam_outlined, size: 26), 
            onPressed: () {}
          ),
          IconButton(
            icon: const Icon(Icons.call_outlined, size: 24), 
            onPressed: () {}
          ),
          IconButton(
            icon: const Icon(Icons.more_vert), 
            onPressed: () {}
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: NetworkImage("https://user-images.githubusercontent.com/15075759/28719144-86dc0f70-73b1-11e7-911d-60d70fcded21.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black12, BlendMode.dstATop),
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  return _buildMessageBubble(_messages[index]);
                },
              ),
            ),
            _buildBottomInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel msg) {
    return Align(
      alignment: msg.isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        child: Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(8),
              topRight: const Radius.circular(8),
              bottomLeft: Radius.circular(msg.isSentByMe ? 8 : 0),
              bottomRight: Radius.circular(msg.isSentByMe ? 0 : 8),
            )
          ),
          color: msg.isSentByMe ? const Color(0xffdcf8c6) : Colors.white,
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: 10,
                  right: msg.isSentByMe ? 65 : 50,
                  top: 8,
                  bottom: 15,
                ),
                child: Text(
                  msg.text,
                  style: const TextStyle(fontSize: 15.5),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 8,
                child: Row(
                  children: [
                    Text(
                      msg.time,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (msg.isSentByMe)
                      const Icon(
                        Icons.done_all,
                        size: 15,
                        color: Colors.blue,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomInputArea() {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _msgController,
                textAlignVertical: TextAlignVertical.center,
                keyboardType: TextInputType.multiline,
                maxLines: 5,
                minLines: 1,
                onChanged: (val) {
                  setState(() {
                    _isTyping = val.trim().isNotEmpty;
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Message",
                  hintStyle: const TextStyle(fontSize: 16),
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.emoji_emotions_outlined, color: Colors.grey),
                    onPressed: () {},
                  ),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.attach_file, color: Colors.grey),
                        onPressed: () {},
                      ),
                      if (!_isTyping)
                        IconButton(
                          icon: const Icon(Icons.camera_alt, color: Colors.grey),
                          onPressed: () {},
                        ),
                    ],
                  ),
                  contentPadding: const EdgeInsets.all(10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xff128C7E),
            child: IconButton(
              icon: Icon(
                _isTyping ? Icons.send : Icons.mic, 
                color: Colors.white,
                size: 24,
              ),
              onPressed: _isTyping ? _sendMessage : null,
            ),
          ),
        ],
      ),
    );
  }
}

class MessageModel {
  final String text;
  final String time;
  final bool isSentByMe;

  MessageModel({
    required this.text,
    required this.time,
    required this.isSentByMe,
  });
}
