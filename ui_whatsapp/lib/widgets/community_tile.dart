import 'package:flutter/material.dart';
import '../models/community.dart';

class CommunityTile extends StatelessWidget {

  final CommunityModel community;

  const CommunityTile({super.key, required this.community});

  @override
  Widget build(BuildContext context) {

    return ListTile(

      leading: const CircleAvatar(
        child: Icon(Icons.groups),
      ),

      title: Text(
        community.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),

      subtitle: Text(community.members),

    );
  }
}