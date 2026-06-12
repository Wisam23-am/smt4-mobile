import 'package:flutter/material.dart';
import '../models/status.dart';
import '../widgets/status_tile.dart';

class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key});

  @override
  Widget build(BuildContext context) {

    return ListView(
      children: [

        const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            "Status",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),

        ListTile(
          leading: const CircleAvatar(
            radius: 26,
            child: Icon(Icons.add),
          ),
          title: const Text("My Status"),
          subtitle: const Text("Tap to add status update"),
        ),

        const Divider(),

        ...statusList.map((status) => StatusTile(status: status)),

      ],
    );
  }
}