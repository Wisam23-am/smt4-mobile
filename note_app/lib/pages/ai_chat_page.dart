import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:note_app/models/note.dart';
import 'package:note_app/pages/add_edit_note_page.dart';
import 'package:note_app/services/ai_service.dart';

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  String? _selectedFilePath;
  String? _selectedFileName;
  bool _isLoading = false;
  final TextEditingController _instructionController = TextEditingController();

  Future<void> _pickPdf() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      setState(() {
        _selectedFilePath = result.files.single.path;
        _selectedFileName = result.files.single.name;
      });
    }
  }

  Future<void> _generateNote() async {
    if (_selectedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih file PDF terlebih dahulu')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final pdfText = await AiService.extractTextFromPdf(_selectedFilePath!);
      
      if (pdfText == null || pdfText.isEmpty) {
        throw Exception("Gagal membaca teks dari PDF. File mungkin kosong atau berbasis gambar.");
      }

      final instructions = _instructionController.text.isNotEmpty 
          ? _instructionController.text 
          : "Buatlah ringkasan komprehensif dari dokumen ini";

      final noteData = await AiService.generateNoteFromText(pdfText, instructions);

      if (noteData != null) {
        if (!mounted) return;
        
        final Note draftNote = Note(
          isImportant: false,
          number: 0,
          title: noteData['title'] ?? 'Catatan AI',
          description: noteData['description'] ?? '',
          createdTime: DateTime.now(),
        );

        // Buka halaman AddEditNotePage dengan pre-filled data
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddEditNotePage(note: draftNote),
          ),
        );
        if (!mounted) return;
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      debugPrint('UI Error caught: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Generator', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF112D4E))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF112D4E)),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(color: Color(0xFFF9F7F7)),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                const SizedBox(height: 16),
                const Text(
                  "Tarik wawasan alam semesta ke dalam satu catatan instan dengan kekuatan AI.",
                  style: TextStyle(fontSize: 16, color: Color(0xFF112D4E), height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                
                // File Picker Section
                GestureDetector(
                  onTap: _pickPdf,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _selectedFileName != null ? const Color(0xFF3F72AF) : const Color(0xFF112D4E).withOpacity(0.2), width: 2),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFF112D4E).withOpacity(0.05), blurRadius: 20, spreadRadius: 2)
                      ],
                    ),
                    child: Column(
                      children: [
                         Icon(
                          _selectedFileName != null ? Icons.task_alt : Icons.cloud_upload_outlined,
                          size: 64,
                          color: _selectedFileName != null ? const Color(0xFF3F72AF) : const Color(0xFF112D4E).withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _selectedFileName ?? "Tap here to select PDF",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: _selectedFileName != null ? const Color(0xFF112D4E) : const Color(0xFF112D4E).withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
            const SizedBox(height: 32),
                
                // Instruction Input
                TextField(
                  controller: _instructionController,
                  style: const TextStyle(color: Color(0xFF112D4E)),
                  decoration: InputDecoration(
                    labelText: 'Instruksi Khusus (Opsional)',
                    labelStyle: TextStyle(color: const Color(0xFF112D4E).withOpacity(0.6)),
                    hintText: 'Misal: Buatkan 5 poin penting saja...',
                    hintStyle: TextStyle(color: const Color(0xFF112D4E).withOpacity(0.3)),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: const Color(0xFF112D4E).withOpacity(0.1))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: const Color(0xFF112D4E).withOpacity(0.1))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF3F72AF), width: 2)),
                  ),
                  maxLines: 2,
                ),
                
                const Spacer(),
                
                // Submit Button
                if (_isLoading)
                  const Center(child: CircularProgressIndicator(color: Color(0xFF3F72AF)))
                else
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(colors: [Color(0xFF112D4E), Color(0xFF3F72AF)]),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFF112D4E).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(20),
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _generateNote,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.auto_awesome, color: Color(0xFFF9F7F7)),
                          SizedBox(width: 12),
                          Text(
                            'Generate Universe Note',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFF9F7F7)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  ),
),
    );
  }
}
