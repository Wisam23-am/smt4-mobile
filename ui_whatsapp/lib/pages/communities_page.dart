import 'package:flutter/material.dart';
import '../models/community.dart';
import '../widgets/community_tile.dart';

class CommunitiesPage extends StatelessWidget {
  const CommunitiesPage({super.key});

  @override
  Widget build(BuildContext context) {

    return ListView(
      children: [

        ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.add),
          ),
          title: const Text("New Community"),
        ),

        const Divider(),

        ...communityList
            .map((community) => CommunityTile(community: community)),
      ],
    );
  }
}