import 'package:flutter/material.dart';
import 'package:note_app/database/note_database.dart';
import 'package:note_app/models/note.dart';
import 'package:note_app/widgets/note_form_widgets.dart';

class AddEditNotePage extends StatefulWidget {
  final Note? note;
  const AddEditNotePage({super.key, this.note});

  @override
  State<AddEditNotePage> createState() => _AddEditNotePageState();
}

class _AddEditNotePageState extends State<AddEditNotePage> {
  final _formKey = GlobalKey<FormState>();
  late bool isImportant;
  late int number;
  late String title;
  late String description;
  var isUpdateForm = false;

  @override
  void initState() {
    super.initState();
    isImportant = widget.note?.isImportant ?? false;
    number = widget.note?.number ?? 0;
    title = widget.note?.title ?? "";
    description = widget.note?.description ?? "";
    isUpdateForm = widget.note?.id != null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF112D4E)),
        actions: [buildButtonSave()],
      ),
      extendBodyBehindAppBar: false,
      body: Form(
        key: _formKey,
        child: NoteFormWidget(
          isImportant: isImportant,
          number: number,
          title: title,
          description: description,
          onChangeIsImportant: (isImportant) => setState(() => this.isImportant = isImportant),
          onChangeNumber: (number) => setState(() => this.number = number),
          onChangeTitle: (title) => setState(() => this.title = title),
          onChangeDescription: (description) => setState(() => this.description = description),
        ),
      ),
    );
  }

  Widget buildButtonSave() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          foregroundColor: const Color(0xFFF9F7F7),
          backgroundColor: const Color(0xFF112D4E),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () async {
          final isValid = _formKey.currentState?.validate() ?? false;
          if (isValid) {
            if (isUpdateForm) {
              await updateNote();
            } else {
              await addNote();
            }
            if (!mounted) return;
            Navigator.pop(context);
          }
        },
        child: const Text("Save", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Future addNote() async {
    final note = Note(
      isImportant: isImportant,
      number: number,
      title: title,
      description: description,
      createdTime: DateTime.now(),
    );
    await NoteDatabase.instance.create(note);
  }

  Future updateNote() async {
    final updateNoteData = widget.note!.copy(
      isImportant: isImportant,
      number: number,
      title: title,
      description: description,
    );
    await NoteDatabase.instance.updateNote(updateNoteData);
  }
}
