import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../theme/app_theme.dart';

class StudyScheduleScreen extends StatefulWidget {
  const StudyScheduleScreen({super.key});

  @override
  State<StudyScheduleScreen> createState() => _StudyScheduleScreenState();
}

class _StudyScheduleScreenState extends State<StudyScheduleScreen> {
  final List<String> _days = ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
  int _selectedDayIndex = 0;
  Map<String, List<Map<String, String>>> _schedule = {};
  final String _storageKey = 'study_schedule_data';

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final decoded = json.decode(raw) as Map<String, dynamic>;
      setState(() {
        _schedule = decoded.map((k, v) => MapEntry(k, List<Map<String, String>>.from(
          (v as List).map((e) => Map<String, String>.from(e)),
        )));
      });
    } else {
      // جدول افتراضي تعليمي
      _schedule = {
        'السبت': [
          {'time': '08:00 - 09:30', 'subject': 'الرياضيات', 'room': 'قاعة 101'},
          {'time': '10:00 - 11:30', 'subject': 'اللغة العربية', 'room': 'قاعة 203'},
          {'time': '12:00 - 01:00', 'subject': 'التربية الإسلامية', 'room': 'قاعة 105'},
        ],
        'الأحد': [
          {'time': '08:00 - 09:30', 'subject': 'اللغة الإنجليزية', 'room': 'قاعة 202'},
          {'time': '10:00 - 11:30', 'subject': 'الفيزياء', 'room': 'معمل الفيزياء'},
          {'time': '12:00 - 01:00', 'subject': 'الكيمياء', 'room': 'معمل الكيمياء'},
        ],
        'الإثنين': [
          {'time': '08:00 - 09:30', 'subject': 'الرياضيات', 'room': 'قاعة 101'},
          {'time': '10:00 - 11:30', 'subject': 'التاريخ', 'room': 'قاعة 304'},
          {'time': '12:00 - 01:00', 'subject': 'الجغرافيا', 'room': 'قاعة 305'},
        ],
        'الثلاثاء': [
          {'time': '08:00 - 09:30', 'subject': 'اللغة الإنجليزية', 'room': 'قاعة 202'},
          {'time': '10:00 - 11:30', 'subject': 'اللغة العربية', 'room': 'قاعة 203'},
        ],
        'الأربعاء': [
          {'time': '08:00 - 09:30', 'subject': 'الفيزياء', 'room': 'معمل الفيزياء'},
          {'time': '10:00 - 11:30', 'subject': 'الكيمياء', 'room': 'معمل الكيمياء'},
          {'time': '12:00 - 01:00', 'subject': 'التربية الإسلامية', 'room': 'قاعة 105'},
        ],
        'الخميس': [
          {'time': '08:00 - 10:00', 'subject': 'مراجعة شاملة ودروس تقوية', 'room': 'القاعة الكبرى'},
        ],
        'الجمعة': [],
      };
      _saveSchedule();
    }
  }

  Future<void> _saveSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, json.encode(_schedule));
  }

  void _addClassDialog() {
    final timeCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    final roomCtrl = TextEditingController();
    final day = _days[_selectedDayIndex];

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('إضافة حصة ليوم $day', textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.primaryMaroon, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: timeCtrl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(hintText: 'الوقت مثلاً: 08:00 - 09:30', prefixIcon: Icon(Icons.access_time)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: subjectCtrl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(hintText: 'اسم المادة', prefixIcon: Icon(Icons.menu_book)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: roomCtrl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(hintText: 'القاعة أو المكان', prefixIcon: Icon(Icons.location_on_outlined)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryMaroon),
              onPressed: () {
                if (subjectCtrl.text.trim().isNotEmpty) {
                  setState(() {
                    _schedule.putIfAbsent(day, () => []);
                    _schedule[day]!.add({
                      'time': timeCtrl.text.trim().isEmpty ? '--:-- - --:--' : timeCtrl.text.trim(),
                      'subject': subjectCtrl.text.trim(),
                      'room': roomCtrl.text.trim().isEmpty ? '-' : roomCtrl.text.trim(),
                    });
                  });
                  _saveSchedule();
                  Navigator.pop(ctx);
                }
              },
              child: const Text('إضافة', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _removeClass(int index) {
    final day = _days[_selectedDayIndex];
    setState(() {
      _schedule[day]?.removeAt(index);
    });
    _saveSchedule();
  }

  @override
  Widget build(BuildContext context) {
    final day = _days[_selectedDayIndex];
    final classes = _schedule[day] ?? [];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text('الجداول الدراسية', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppTheme.primaryMaroon,
          onPressed: _addClassDialog,
          child: const Icon(Icons.add, color: Colors.white),
        ),
        body: Column(
          children: [
            // شريط أيام الأسبوع الأفقي
            Container(
              height: 56,
              color: AppTheme.softRedTint,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                itemCount: _days.length,
                itemBuilder: (context, idx) {
                  final isSelected = _selectedDayIndex == idx;
                  return Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        _days[idx],
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppTheme.textDark,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppTheme.primaryMaroon,
                      backgroundColor: Colors.white,
                      side: BorderSide(color: isSelected ? AppTheme.primaryMaroon : const Color(0xFFE0E0E0)),
                      onSelected: (val) {
                        if (val) setState(() => _selectedDayIndex = idx);
                      },
                    ),
                  );
                },
              ),
            ),

            // عنوان اليوم
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, color: AppTheme.primaryMaroon, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    'جدول يوم $day',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                  ),
                  const Spacer(),
                  Text(
                    '${classes.length} حصص',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
                  ),
                ],
              ),
            ),

            // قائمة الحصص
            Expanded(
              child: classes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.event_busy, size: 60, color: Colors.grey.shade300),
                          const SizedBox(height: 12),
                          Text('لا توجد حصص مسجلة ليوم $day', style: const TextStyle(color: AppTheme.textMuted, fontSize: 15)),
                          const SizedBox(height: 6),
                          const Text('اضغط + لإضافة حصة جديدة', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: classes.length,
                      itemBuilder: (context, idx) {
                        final cls = classes[idx];
                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: Color(0xFFE2E4E8), width: 1.2),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryMaroon,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cls['subject']!,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textDark),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(Icons.access_time, size: 14, color: AppTheme.textMuted),
                                          const SizedBox(width: 4),
                                          Text(cls['time']!, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                                          const SizedBox(width: 16),
                                          const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textMuted),
                                          const SizedBox(width: 4),
                                          Text(cls['room']!, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 22),
                                  onPressed: () => _removeClass(idx),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
