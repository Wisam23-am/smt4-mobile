import 'package:flutter/material.dart';
import '../models/calls.dart';

class CallTile extends StatelessWidget {

  final CallModel call;

  const CallTile({super.key, required this.call});

  @override
  Widget build(BuildContext context) {

    return ListTile(

      leading: const CircleAvatar(
        child: Icon(Icons.person),
      ),

      title: Text(
        call.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),

      subtitle: Row(
        children: [

          Icon(
            call.isMissed ? Icons.call_missed : Icons.call_made,
            size: 16,
            color: call.isMissed ? Colors.red : Colors.green,
          ),

          const SizedBox(width: 5),

          Text(call.time),
        ],
      ),

      trailing: const Icon(Icons.call),
    );
  }
}