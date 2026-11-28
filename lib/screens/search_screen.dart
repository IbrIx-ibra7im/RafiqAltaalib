import 'package:flutter/material.dart';
import '../data/exam_dataset.dart';
import '../models/exam_models.dart';
import 'model_answers_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<QuestionItem> _filteredQuestions = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _filteredQuestions = ExamDataset.allQuestions;
  }

  void _onSearchChanged(String val) {
    setState(() {
      _query = val.trim().toLowerCase();
      if (_query.isEmpty) {
        _filteredQuestions = ExamDataset.allQuestions;
      } else {
        _filteredQuestions = ExamDataset.allQuestions.where((q) {
          final promptMatch = q.prompt.toLowerCase().contains(_query);
          final answerMatch = q.modelAnswer.toLowerCase().contains(_query);
          final expMatch = q.explanation.toLowerCase().contains(_query);
          final catMatch = q.category.toLowerCase().contains(_query);
          final secMatch = q.sectionNumber.toLowerCase().contains(_query);
          return promptMatch || answerMatch || expMatch || catMatch || secMatch;
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('البحث في أسئلة الملحق'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Input Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'ابحث عن مصطلح، اسم عالم، فصيلة، أو جزء من السؤال...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF1B5E20)),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Search Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _query.isEmpty ? 'جميع الأسئلة (${_filteredQuestions.length})' : 'نتائج البحث: ${_filteredQuestions.length}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Results List
          Expanded(
            child: _filteredQuestions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 60, color: Colors.grey[400]),
                        const SizedBox(height: 12),
                        Text(
                          'لا توجد أسئلة تطابق "$_query"',
                          style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    itemCount: _filteredQuestions.length,
                    itemBuilder: (context, index) {
                      final q = _filteredQuestions[index];
                      return Card(
                        elevation: 1.5,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF1B5E20).withValues(alpha: 0.1),
                            child: const Icon(Icons.eco, color: Color(0xFF1B5E20), size: 20),
                          ),
                          title: Text(
                            q.prompt,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                '${q.sectionNumber} • ${q.category}',
                                style: const TextStyle(color: Color(0xFF2E7D32), fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                q.modelAnswer,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.grey[700], fontSize: 12),
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                          isThreeLine: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ModelAnswersScreen(initialSectionId: _mapSectionId(q.id)),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _mapSectionId(String id) {
    if (id.startsWith('q1')) return 'sec_1';
    if (id.startsWith('q2')) return 'sec_2';
    if (id.startsWith('q3')) return 'sec_3';
    return 'sec_4';
  }
}
