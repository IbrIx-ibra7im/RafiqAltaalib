import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../theme/app_theme.dart';

class StudyNotesScreen extends StatefulWidget {
  const StudyNotesScreen({super.key});

  @override
  State<StudyNotesScreen> createState() => _StudyNotesScreenState();
}

class _StudyNotesScreenState extends State<StudyNotesScreen> {
  List<Map<String, dynamic>> _notes = [];
  final String _storageKey = 'study_notes_data';

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      setState(() {
        _notes = List<Map<String, dynamic>>.from(json.decode(raw));
      });
    }
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, json.encode(_notes));
  }

  void _addOrEditNoteDialog({int? editIndex}) {
    final titleCtrl = TextEditingController(
      text: editIndex != null ? _notes[editIndex]['title'] as String : '',
    );
    final contentCtrl = TextEditingController(
      text: editIndex != null ? _notes[editIndex]['content'] as String : '',
    );
    String selectedColor = editIndex != null
        ? (_notes[editIndex]['color'] as String? ?? 'blue')
        : 'blue';

    final colors = {
      'blue': AppTheme.primaryBlue,
      'teal': Colors.teal.shade700,
      'indigo': Colors.indigo.shade700,
      'orange': Colors.orange.shade700,
      'purple': Colors.purple.shade700,
    };

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              editIndex != null ? 'تعديل الملاحظة' : 'إضافة ملاحظة جديدة',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.primaryMaroon, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    textAlign: TextAlign.right,
                    decoration: const InputDecoration(
                      hintText: 'عنوان الملاحظة',
                      prefixIcon: Icon(Icons.title),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: contentCtrl,
                    textAlign: TextAlign.right,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: 'اكتب ملاحظتك أو فكرتك هنا...',
                      prefixIcon: Icon(Icons.notes),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('لون الملاحظة:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: colors.entries.map((e) {
                      final isSelected = selectedColor == e.key;
                      return GestureDetector(
                        onTap: () => setDialogState(() => selectedColor = e.key),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: e.value,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.black : Colors.transparent,
                              width: isSelected ? 3 : 0,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 18)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryMaroon),
                onPressed: () {
                  if (titleCtrl.text.trim().isNotEmpty) {
                    final note = {
                      'title': titleCtrl.text.trim(),
                      'content': contentCtrl.text.trim(),
                      'color': selectedColor,
                      'date': DateTime.now().toIso8601String(),
                    };
                    setState(() {
                      if (editIndex != null) {
                        _notes[editIndex] = note;
                      } else {
                        _notes.insert(0, note);
                      }
                    });
                    _saveNotes();
                    Navigator.pop(ctx);
                  }
                },
                child: Text(editIndex != null ? 'حفظ التعديل' : 'إضافة', style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteNote(int index) {
    setState(() => _notes.removeAt(index));
    _saveNotes();
  }

  Color _getNoteColor(String colorName) {
    switch (colorName) {
      case 'blue': return AppTheme.primaryBlue;
      case 'teal': return Colors.teal.shade700;
      case 'indigo': return Colors.indigo.shade700;
      case 'orange': return Colors.orange.shade700;
      case 'purple': return Colors.purple.shade700;
      default: return AppTheme.primaryBlue;
    }
  }

  Color _getNoteBackground(String colorName) {
    switch (colorName) {
      case 'blue': return const Color(0xFFF0F7FF);
      case 'teal': return Colors.teal.shade50;
      case 'indigo': return Colors.indigo.shade50;
      case 'orange': return Colors.orange.shade50;
      case 'purple': return Colors.purple.shade50;
      default: return const Color(0xFFF0F7FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text('ملاحظات', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppTheme.primaryMaroon,
          onPressed: () => _addOrEditNoteDialog(),
          child: const Icon(Icons.add, color: Colors.white),
        ),
        body: _notes.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.note_alt_outlined, size: 70, color: Colors.grey.shade300),
                    const SizedBox(height: 14),
                    const Text('لا توجد ملاحظات بعد', style: TextStyle(color: AppTheme.textMuted, fontSize: 16)),
                    const SizedBox(height: 6),
                    const Text('اضغط + لكتابة أول ملاحظة', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _notes.length,
                itemBuilder: (context, idx) {
                  final note = _notes[idx];
                  final colorName = note['color'] as String? ?? 'red';
                  final noteColor = _getNoteColor(colorName);
                  final noteBg = _getNoteBackground(colorName);
                  final dateStr = note['date'] != null
                      ? DateTime.tryParse(note['date'] as String)
                      : null;
                  final formattedDate = dateStr != null
                      ? '${dateStr.year}/${dateStr.month}/${dateStr.day}'
                      : '';

                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 12),
                    color: noteBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: noteColor.withAlpha(80), width: 1.2),
                    ),
                    child: InkWell(
                      onTap: () => _addOrEditNoteDialog(editIndex: idx),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(shape: BoxShape.circle, color: noteColor),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    note['title'] as String,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: noteColor,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 22),
                                  onPressed: () => _deleteNote(idx),
                                ),
                              ],
                            ),
                            if ((note['content'] as String).isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                note['content'] as String,
                                style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF333333)),
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            if (formattedDate.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(
                                formattedDate,
                                style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
