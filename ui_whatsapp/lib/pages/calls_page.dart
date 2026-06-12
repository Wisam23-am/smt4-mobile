import 'package:flutter/material.dart';
import '../models/calls.dart';
import '../widgets/call_tile.dart';

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {

    return ListView.builder(

      itemCount: callList.length,

      itemBuilder: (context, index) {

        return CallTile(
          call: callList[index],
        );
      },
    );
  }
}