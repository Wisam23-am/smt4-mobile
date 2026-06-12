import 'package:flutter/material.dart';

import 'chats_page.dart';
import 'updates_page.dart';
import 'communities_page.dart';
import 'calls_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;
  late PageController _pageController;

  final pages = const [
    ChatsPage(),
    UpdatesPage(),
    CommunitiesPage(),
    CallsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "WhatsApp",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5),
        ),

        actions: const [
          Icon(Icons.camera_alt_outlined),

          SizedBox(width: 20),

          Icon(Icons.more_vert),

          SizedBox(width: 10),
        ],
      ),

      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        children: pages,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff25D366),
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        onPressed: () {},

        child: const Icon(Icons.add_comment, color: Colors.white),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,

        onTap: (index) {
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },

        selectedItemColor: const Color(0xff25D366),
        unselectedItemColor: Colors.grey,

        type: BottomNavigationBarType.fixed,

        elevation: 0,
        backgroundColor: Colors.white,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat),
            label: "Chats",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.data_usage),
            activeIcon: Icon(Icons.data_usage_rounded),
            label: "Updates",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.groups_outlined),
            activeIcon: Icon(Icons.groups),
            label: "Communities",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.call_outlined),
            activeIcon: Icon(Icons.call),
            label: "Calls",
          ),
        ],
      ),
    );
  }
}
