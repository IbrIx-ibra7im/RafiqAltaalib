import 'package:flutter/material.dart';
import '../data/exam_dataset.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final meta = ExamDataset.metaData;

    return Scaffold(
      appBar: AppBar(
        title: const Text('عن الامتحان والمقرر'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // University Badge Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.account_balance, size: 48, color: Colors.white),
                  const SizedBox(height: 12),
                  Text(
                    meta.university,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    meta.college,
                    style: const TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      meta.semester,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Official Course Info Card
            _buildSectionCard(
              title: 'بيانات ورقة الامتحان الرسمية',
              icon: Icons.description,
              children: [
                _buildInfoRow('المقرر الدراسي:', meta.courseName),
                _buildInfoRow('أستاذ المقرر:', meta.instructor),
                _buildInfoRow('جلسة الامتحان:', meta.examSession),
                _buildInfoRow('الزمن المخصص:', meta.duration),
                _buildInfoRow('عدد صفحات الامتحان:', '4 صفحات'),
                _buildInfoRow('مجموع الأسئلة:', '4 أسئلة رئيسية تضم 27 سؤالاً فرعياً'),
              ],
            ),

            const SizedBox(height: 16),

            // Study Advice Card
            _buildSectionCard(
              title: 'إرشادات ونصائح لمذاكرة تصنيف النبات (1)',
              icon: Icons.tips_and_updates,
              children: const [
                Text(
                  '1. التركيز على تاريخ علم التصنيف والمراحل الانتقالية من النظم الاصطناعية (لينيوس وثيوفراستوس) إلى النظم الطبيعية (دي جوسييه وراي) ثم النظم التطورية (آيشلر وإنجلر).',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
                SizedBox(height: 8),
                Text(
                  '2. إتقان المصطلحات التصنيفية بدقة (علم التصنيف، التسمية الثنائية، التصنيف الطبيعي والمظهري).',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
                SizedBox(height: 8),
                Text(
                  '3. حفظ تركيب شعرة القطن (الكيوتيكل، الجدار الابتدائي، الجدار الثانوي، واللومن) وأثر التلافيف في الغزل.',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
                SizedBox(height: 8),
                Text(
                  '4. استيعاب الصفات التكافلية الحيوية (الميكوريزا في الموالح، وبكتيريا الرايزوبيوم في الفصيلة الفراشية وشجرة الهشاب).',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1B5E20), size: 22),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
