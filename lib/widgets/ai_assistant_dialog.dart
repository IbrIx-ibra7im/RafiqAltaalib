import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AiAssistantDialog extends StatefulWidget {
  const AiAssistantDialog({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AiAssistantDialog(),
    );
  }

  @override
  State<AiAssistantDialog> createState() => _AiAssistantDialogState();
}

class _AiAssistantDialogState extends State<AiAssistantDialog> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [
    {
      'isUser': false,
      'text': 'أهلاً بك يا بطل! أنا "مساعد رفيق الطالب الذكي" 🤖. كيف يمكنني مساعدتك في دراستك اليوم؟ يمكنك سؤالي عن شرح أي مفهوم، تلخيص درس، أو توليد أسئلة اختبارية سريعة!',
      'time': 'الآن',
    }
  ];

  final List<String> _quickPrompts = [
    '💡 نصيحة لتثبيت الحفظ والمذاكرة',
    '📝 كيف أحل أسئلة الصواب والخطأ بتركيز؟',
    '⏳ كيف أستخدم تقنية بومودورو بفاعلية؟',
    '❓ اطرح علي سؤالاً اختبارياً سريعاً',
  ];

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add({
        'isUser': true,
        'text': text.trim(),
        'time': 'الآن',
      });
    });
    _msgController.clear();
    _scrollToBottom();

    // محاكاة الإجابة الذكية من مساعد ذاكر
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      String reply = '';
      final lower = text.toLowerCase();

      if (lower.contains('نصيح') || lower.contains('حفظ') || lower.contains('تثبيت')) {
        reply = 'أفضل طريقة لتثبيت الحفظ هي "الاسترجاع النشط والتكرار المتباعد": بعد قراءة الدرس، أغلق الملخص وحاول كتابة أهم 5 نقاط من ذاكرتك، ثم كرر مراجعتها بعد 24 ساعة، ثم بعد 3 أيام!';
      } else if (lower.contains('سؤال') || lower.contains('اختبار')) {
        reply = 'سؤال سريع لك:\n"تقنية الاسترجاع النشط (Active Recall) أكثر فاعلية في تثبيت المعلومات من إعادة القراءة السلبية المتكررة."\nهل العبارة (صح) أم (خطأ)؟\n\nالجواب: العبارة صحيحة تماماً! لأن استدعاء المعلومة يقوي الروابط العصبية في الدماغ.';
      } else if (lower.contains('بومودورو') || lower.contains('وقت')) {
        reply = 'تقنية بومودورو البسيطة والفعالة:\n1. اختر مادة واحدة وركز عليها 25 دقيقة دون أي مشتتات.\n2. خذ استراحة 5 دقائق لتجديد طاقتك الذهنية.\n3. كرر ذلك 4 مرات ثم استمتع باستراحة طويلة (20 دقيقة)!';
      } else if (lower.contains('صواب') || lower.contains('خطأ')) {
        reply = 'في أسئلة الصواب والخطأ، انتبه للكلمات القطعية مثل (دائماً، أبداً، فقط، جميع) فغالباً ما تشير إلى خطأ في العبارة، بينما الكلمات المرنة مثل (غالباً، قد، في بعض الأحيان) تشير إلى عبارة صحيحة!';
      } else {
        reply = 'سؤال ممتاز! في تطبيق رفيق الطالب تجد كل الملخصات مصنفة بوحدات دقيقة وبنك أسئلة شامل يغطي هذا المفهوم. استمر في التدرب عبر الاختبارات التفاعلية وستلاحظ تقدماً كبيراً في درجاتك بإذن الله!';
      }

      setState(() {
        _messages.add({
          'isUser': false,
          'text': reply,
          'time': 'الآن',
        });
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.82,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // ترويسة نافذة البوت
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: AppTheme.primaryMaroon,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(40),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'المساعد الذكي (رفيق الطالب AI)',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'جاهز لمساعدتك في المذاكرة وتلخيص الدروس',
                          style: TextStyle(color: Color(0xFFE3F2FD), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // قائمة الرسائل
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, idx) {
                  final msg = _messages[idx];
                  final isUser = msg['isUser'] as bool;
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      decoration: BoxDecoration(
                        color: isUser ? AppTheme.primaryMaroon : const Color(0xFFF2F4F7),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isUser ? 16 : 4),
                          bottomRight: Radius.circular(isUser ? 4 : 16),
                        ),
                      ),
                      child: Text(
                        msg['text'] as String,
                        style: TextStyle(
                          color: isUser ? Colors.white : const Color(0xFF1F1F1F),
                          fontSize: 14.5,
                          height: 1.5,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // اقتراحات الأسئلة السريعة
            SizedBox(
              height: 42,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _quickPrompts.length,
                itemBuilder: (context, i) {
                  final prompt = _quickPrompts[i];
                  return Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: ActionChip(
                      label: Text(prompt, style: const TextStyle(fontSize: 12)),
                      backgroundColor: const Color(0xFFEBF3FB),
                      side: const BorderSide(color: Color(0xFFC7DEFA)),
                      onPressed: () => _sendMessage(prompt),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // حقل كتابة الرسالة
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6F8),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFE2E4E8)),
                      ),
                      child: TextField(
                        controller: _msgController,
                        textAlign: TextAlign.right,
                        decoration: const InputDecoration(
                          hintText: 'اسأل المساعد الذكي عن أي سؤال...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        ),
                        onSubmitted: _sendMessage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppTheme.primaryMaroon,
                    radius: 22,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: () => _sendMessage(_msgController.text),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
