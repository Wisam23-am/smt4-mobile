import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:note_app/database/note_database.dart';
import 'package:note_app/models/note.dart';
import 'package:note_app/pages/add_edit_note_page.dart';
import 'package:note_app/widgets/note_card_widgets.dart';
import 'package:note_app/pages/note_detail_page.dart';
import 'package:note_app/pages/ai_chat_page.dart';

class NotePage extends StatefulWidget {
  const NotePage({super.key});

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  List<Note> notes = [];
  var isLoading = false;
  var isFirstLoad = true;
  String searchQuery = "";
  final TextEditingController searchController = TextEditingController();

  List<Note> get filteredNotes {
    if (searchQuery.isEmpty) return notes;
    return notes.where((note) {
      final titleLower = note.title.toLowerCase();
      final descLower = note.description.toLowerCase();
      final queryLower = searchQuery.toLowerCase();
      return titleLower.contains(queryLower) || descLower.contains(queryLower);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    refreshNotes();
  }

  Future refreshNotes() async {
    setState(() => isLoading = true);
    notes = await NoteDatabase.instance.getAllNotes();
    if (mounted) {
      setState(() {
        isLoading = false;
        isFirstLoad = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text("Shem Notes", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFF9F7F7))),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF112D4E), Color(0xFF3F72AF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF112D4E).withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) => setState(() => searchQuery = value),
                  style: const TextStyle(color: Color(0xFF112D4E)),
                  decoration: InputDecoration(
                    hintText: "Cari catatan...",
                    hintStyle: TextStyle(color: const Color(0xFF112D4E).withOpacity(0.4)),
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF3F72AF)),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),
            ),
          ),
          if (isFirstLoad && isLoading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Color(0xFF3F72AF))))
          else if (filteredNotes.isEmpty && !isLoading)
            SliverFillRemaining(
              child: Center(
                child: Text(
                  searchQuery.isNotEmpty ? "Catatan tidak ditemukan!" : "Belum ada catatan. Buat yang pertama!", 
                  style: const TextStyle(color: Color(0xFF112D4E), fontSize: 16)
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              sliver: SliverMasonryGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childCount: filteredNotes.length,
                itemBuilder: (context, index) {
                  final note = filteredNotes[index];
                  return GestureDetector(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NoteDetailPage(id: note.id ?? 0),
                        ),
                      );
                      refreshNotes();
                    },
                    child: NoteCardWidget(note: note, index: index),
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFF442500), Color(0xFF112D4E)]),
              boxShadow: [
                BoxShadow(color: const Color(0xFF442500).withOpacity(0.5), blurRadius: 15, spreadRadius: 1),
              ],
            ),
            child: FloatingActionButton(
              heroTag: 'ai_btn',
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: const Icon(Icons.auto_awesome, color: Color(0xFFF9F7F7), size: 28),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AiChatPage()),
                );
                refreshNotes();
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFF3F72AF), Color(0xFF112D4E)]),
              boxShadow: [
                BoxShadow(color: const Color(0xFF3F72AF).withOpacity(0.5), blurRadius: 15, spreadRadius: 1),
                BoxShadow(color: const Color(0xFF112D4E).withOpacity(0.5), blurRadius: 15, spreadRadius: 1),
              ],
            ),
            child: FloatingActionButton(
              heroTag: 'add_btn',
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: const Icon(Icons.add, color: Color(0xFFF9F7F7), size: 32),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddEditNotePage())
                );
                refreshNotes();
              },
            ),
          ),
        ],
      ),
    );
  }
}
