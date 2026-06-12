class CallModel {
  final String name;
  final String time;
  final bool isMissed;

  CallModel({
    required this.name,
    required this.time,
    required this.isMissed,
  });
}

List<CallModel> callList = [

  CallModel(
    name: "Mas Rendy",
    time: "Yesterday, 13:00",
    isMissed: false,
  ),

  CallModel(
    name: "Mas Miftah",
    time: "Yesterday, 18:00",
    isMissed: true,
  ),

];