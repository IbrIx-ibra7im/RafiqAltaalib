import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../theme/app_theme.dart';

class SchoolBagScreen extends StatefulWidget {
  const SchoolBagScreen({super.key});

  @override
  State<SchoolBagScreen> createState() => _SchoolBagScreenState();
}

class _SchoolBagScreenState extends State<SchoolBagScreen> {
  List<Map<String, dynamic>> _items = [];
  final String _storageKey = 'school_bag_items';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      setState(() {
        _items = List<Map<String, dynamic>>.from(json.decode(raw));
      });
    } else {
      // عناصر افتراضية للحقيبة المدرسية
      _items = [
        {'name': 'كتاب الرياضيات', 'icon': 'calculate', 'checked': false},
        {'name': 'دفتر اللغة العربية', 'icon': 'edit_note', 'checked': false},
        {'name': 'كتاب اللغة الإنجليزية', 'icon': 'language', 'checked': false},
        {'name': 'أقلام وأدوات مكتبية', 'icon': 'edit', 'checked': false},
        {'name': 'آلة حاسبة علمية', 'icon': 'calculate', 'checked': false},
        {'name': 'زجاجة ماء', 'icon': 'water_drop', 'checked': false},
      ];
      _saveItems();
    }
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, json.encode(_items));
  }

  IconData _getIcon(String name) {
    switch (name) {
      case 'calculate': return Icons.calculate_rounded;
      case 'edit_note': return Icons.edit_note_rounded;
      case 'language': return Icons.language_rounded;
      case 'edit': return Icons.edit_rounded;
      case 'water_drop': return Icons.water_drop_rounded;
      case 'backpack': return Icons.backpack_rounded;
      default: return Icons.inventory_2_rounded;
    }
  }

  void _addItemDialog() {
    final nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('إضافة عنصر جديد للحقيبة', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.primaryMaroon, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: nameCtrl,
            textAlign: TextAlign.right,
            decoration: const InputDecoration(
              hintText: 'اسم العنصر (كتاب، دفتر، أداة...)',
              prefixIcon: Icon(Icons.add_circle_outline),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryMaroon),
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty) {
                  setState(() {
                    _items.add({'name': nameCtrl.text.trim(), 'icon': 'backpack', 'checked': false});
                  });
                  _saveItems();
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

  void _toggleItem(int index) {
    setState(() {
      _items[index]['checked'] = !(_items[index]['checked'] as bool);
    });
    _saveItems();
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
    _saveItems();
  }

  void _resetAll() {
    setState(() {
      for (var item in _items) {
        item['checked'] = false;
      }
    });
    _saveItems();
  }

  @override
  Widget build(BuildContext context) {
    final checkedCount = _items.where((i) => i['checked'] == true).length;
    final progress = _items.isEmpty ? 0.0 : checkedCount / _items.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text('الحقيبة المدرسية', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              tooltip: 'إعادة تعيين الحقيبة',
              onPressed: _resetAll,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppTheme.primaryMaroon,
          onPressed: _addItemDialog,
          child: const Icon(Icons.add, color: Colors.white),
        ),
        body: Column(
          children: [
            // شريط التقدم
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: AppTheme.softRedTint,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'تجهيز الحقيبة: $checkedCount من ${_items.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primaryMaroon),
                      ),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryMaroon),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      color: AppTheme.primaryMaroon,
                      backgroundColor: const Color(0xFFBBDEFB),
                    ),
                  ),
                ],
              ),
            ),

            // قائمة العناصر
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('الحقيبة فارغة. اضغط + لإضافة عنصر.', style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _items.length,
                      itemBuilder: (context, idx) {
                        final item = _items[idx];
                        final isChecked = item['checked'] as bool;
                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isChecked ? Colors.green.shade300 : const Color(0xFFE2E4E8),
                              width: 1.2,
                            ),
                          ),
                          color: isChecked ? Colors.green.shade50 : Colors.white,
                          child: ListTile(
                            leading: Icon(
                              _getIcon(item['icon'] as String),
                              color: isChecked ? Colors.green : AppTheme.primaryMaroon,
                              size: 28,
                            ),
                            title: Text(
                              item['name'] as String,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                decoration: isChecked ? TextDecoration.lineThrough : null,
                                color: isChecked ? Colors.green.shade700 : AppTheme.textDark,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Checkbox(
                                  value: isChecked,
                                  activeColor: Colors.green,
                                  onChanged: (_) => _toggleItem(idx),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 22),
                                  onPressed: () => _removeItem(idx),
                                ),
                              ],
                            ),
                            onTap: () => _toggleItem(idx),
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
