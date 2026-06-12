class ChatModel {
  final String name;
  final String message;
  final String time;
  final String avatar;
  final int unread;

  ChatModel({
    required this.name,
    required this.message,
    required this.time,
    required this.avatar,
    required this.unread,
  });
}

List<ChatModel> chats = [
  ChatModel(
    name: "Budi",
    message: "Hari ini belajar Flutter?",
    time: "11:26 AM",
    avatar:
        "https://user-images.githubusercontent.com/75456232/211172515-f84140b8-02cb-42db-b7a1-c2775ec4af02.png",
    unread: 0,
  ),
  ChatModel(
    name: "Rosa",
    message: "Belajar FLutter Menyenangkan",
    time: "9:28 AM",
    avatar:
        "https://user-images.githubusercontent.com/75456232/211172543-bfda6e09-dae1-432a-88da-a85957a92da3.png",
    unread: 4,
  ),
  ChatModel(
    name: "Johan",
    message: "Apakah kuliah sudah dimulai?",
    time: "8:15 AM",
    avatar:
        "https://user-images.githubusercontent.com/75456232/211172564-dbece7fd-f4ab-4dd2-8444-0d0e97c02216.png",
    unread: 0,
  ),
];
