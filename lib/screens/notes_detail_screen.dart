import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:link_text/link_text.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'notes_screen.dart';
class NoteDetailScreen extends StatefulWidget {
  final Note note;

  const NoteDetailScreen({Key? key, required this.note}) : super(key: key);

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: widget.note.content);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> saveNote() async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = prefs.getString('handykit_notes');

    if (notesJson != null) {
      final List<dynamic> decoded = json.decode(notesJson);
      List<Note> notes = decoded.map((item) => Note.fromJson(item)).toList();

      final index = notes.indexWhere((n) => n.id == widget.note.id);
      if (index != -1) {
        notes[index] = Note(
          id: widget.note.id,
          title: _titleController.text.isEmpty ? 'Untitled Note' : _titleController.text,
          content: _contentController.text,
          createdAt: widget.note.createdAt,
          updatedAt: DateTime.now(),
          color: widget.note.color,
        );

        final notesJsonString = json.encode(notes.map((n) => n.toJson()).toList());
        await prefs.setString('handykit_notes', notesJsonString);

        setState(() {
          isEditing = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Note saved successfully')),
        );

        // Pop with true to indicate changes were made
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context, true),
                    ),
                    const Text(
                      'Note Details',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isEditing ? Icons.save : Icons.edit,
                        color: const Color(0xFF4A90E2),
                        size: 28,
                      ),
                      onPressed: () {
                        if (isEditing) {
                          saveNote();
                        } else {
                          setState(() => isEditing = true);
                        }
                      },
                    ),
                  ],
                ),
              ),
              // Note Content
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: widget.note.color,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: isEditing
                        ? Column(
                      children: [
                        TextField(
                          controller: _titleController,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Note Title',
                            border: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0x33000000),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _contentController,
                          maxLines: null,
                          minLines: 10,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF444444),
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Note Content',
                            border: InputBorder.none,
                          ),
                        ),
                      ],
                    )
                        : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.note.title,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Created: ${_formatDate(widget.note.createdAt)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF666666),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Updated: ${_formatDate(widget.note.updatedAt)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF666666),
                          ),
                        ),
                        Container(
                          height: 2,
                          margin: const EdgeInsets.symmetric(vertical: 16),
                          color: Colors.black.withOpacity(0.1),
                        ),
                    LinkText(
                      widget.note.content,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF444444),
                        height: 1.5,
                      ),
                      linkStyle: const TextStyle(
                        fontSize: 16,
                        color: Colors.blue,

                        height: 1.5,
                      ),
                      onLinkTap: (url) async {
                        final uri = Uri.parse(url);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        } else {
                          // Optional: show error snackbar
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Could not open $url')),
                          );
                        }
                      },
                    ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year} • ${date.hour % 12 == 0 ? 12 : date.hour % 12}:${date.minute.toString().padLeft(2, '0')} ${date.hour >= 12 ? 'PM' : 'AM'}';
  }
}