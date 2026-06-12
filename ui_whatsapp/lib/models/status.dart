class StatusModel {
  final String name;
  final String time;
  final String avatar;

  StatusModel({
    required this.name,
    required this.time,
    required this.avatar,
  });
}

List<StatusModel> statusList = [
  StatusModel(
      name: "Pak Ridho",
      time: "10 minutes ago",
      avatar: "https://i.pravatar.cc/150?img=5"),
  StatusModel(
      name: "Mas Dzul",
      time: "30 minutes ago",
      avatar: "https://i.pravatar.cc/150?img=6"),
];