import 'package:flutter/material.dart';
import '../models/status.dart';

class StatusTile extends StatelessWidget {
  final StatusModel status;

  const StatusTile({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        radius: 26,
        backgroundImage: NetworkImage(status.avatar),
      ),
      title: Text(
        status.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(status.time),
    );
  }
}