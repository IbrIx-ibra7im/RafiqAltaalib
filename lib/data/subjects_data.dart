import 'package:flutter/material.dart';

class SubjectItem {
  final String id;
  final String name;
  final IconData icon;
  final String summary;
  final int lessonsCount;
  final int quizCount;
  final List<SubjectLesson> lessons;

  const SubjectItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.summary,
    required this.lessonsCount,
    required this.quizCount,
    this.lessons = const [],
  });
}

class SubjectLesson {
  final String id;
  final String title;
  final String duration;
  final String content;
  final List<String> bulletPoints;

  const SubjectLesson({
    required this.id,
    required this.title,
    required this.duration,
    required this.content,
    this.bulletPoints = const [],
  });
}

class SubjectsData {
  static final List<SubjectItem> allSubjects = [
    const SubjectItem(
      id: 'islamic',
      name: 'التربية الإسلامية',
      icon: Icons.menu_book_rounded,
      summary: 'ملخص شامل في العقيدة الإسلامية، الفقه، السيرة النبوية، وتفسير القرآن الكريم.',
      lessonsCount: 14,
      quizCount: 45,
      lessons: [
        SubjectLesson(
          id: 'isl_1',
          title: 'الوحدة الأولى: العقيدة وأركان الإيمان',
          duration: '35 دقيقة',
          content: 'دراسة أركان الإيمان الستة: الإيمان بالله وملائكته وكتبه ورسله واليوم الآخر والقدر خيره وشره، مع الأدلة العقلية والنقلية وآثار الإيمان في سلوك الفرد والمجتمع.',
          bulletPoints: [
            'مفهوم التوحيد وأقسامه: الربوبية، الألوهية، والأسماء والصفات.',
            'أثر الإيمان باليوم الآخر في استقامة السلوك البشري.',
            'حقيقة القضاء والقدر والتوازن بين الأخذ بالأسباب والتوكل.',
          ],
        ),
        SubjectLesson(
          id: 'isl_2',
          title: 'الوحدة الثانية: فقه العبادات والمعاملات',
          duration: '40 دقيقة',
          content: 'أحكام الطهارة والصلاة والصيام والزكاة والحج، بالإضافة إلى مبادئ المعاملات المالية الإسلامية والتحذير من الربا والغش.',
          bulletPoints: [
            'شروط وأركان ومبطلات الصلاة.',
            'مقاصد الزكاة في تحقيق التكافل الاجتماعي والتوازن المالي.',
            'فقه المعاملات الحديثة وأسس البيوع الجائزة والمحرمة.',
          ],
        ),
        SubjectLesson(
          id: 'isl_3',
          title: 'الوحدة الثالثة: السيرة النبوية والشمائل المحمدية',
          duration: '30 دقيقة',
          content: 'أبرز المحطات في حياة النبي ﷺ من البعثة إلى الهجرة وبناء الدولة الإسلامية في المدينة المنورة ودروس القيادة النبوية.',
          bulletPoints: [
            'أهمية وثيقة المدينة كأول دستور مدني يضمن حقوق المواطنة.',
            'أخلاق النبي ﷺ في السلم والحرب ومعاملة غير المسلمين.',
            'الدروس المستفادة من غزوة بدر وأحد وفتح مكة.',
          ],
        ),
      ],
    ),
    const SubjectItem(
      id: 'arabic',
      name: 'اللغة العربية',
      icon: Icons.border_color_rounded,
      summary: 'قواعد النحو والصرف، البلاغة والأدب، وفنون التعبير والنصوص المقررة.',
      lessonsCount: 18,
      quizCount: 60,
      lessons: [
        SubjectLesson(
          id: 'ar_1',
          title: 'النحو: إعراب الجمل والمواقع الإعرابية',
          duration: '45 دقيقة',
          content: 'الجمل التي لها محل من الإعراب والجمل التي لا محل لها من الإعراب، وإعراب الفاعل والمفعولات والمبتدأ والخبر وتطبيقات شاملة.',
          bulletPoints: [
            'الجملة الخبرية وجملة الحال وجملة النعت والمضاف إليه.',
            'الفروق الدقيقة في إعراب التمييز والحال والمفعول المطلق.',
            'حروف الجر الزائدة وإعراب ما بعدها لفظاً ومعنى.',
          ],
        ),
        SubjectLesson(
          id: 'ar_2',
          title: 'البلاغة: علم البيان وعلم البديع',
          duration: '35 دقيقة',
          content: 'التشبيه بأنواعه، الاستعارة التصريحية والمكنية، الكناية، والمحسنات البديعية كالطباق والجناس والتورية وسر جمال كل منها.',
          bulletPoints: [
            'الفرق بين الاستعارة المكنية والتصريحية وأثرهما في المعنى.',
            'أغراض الكناية وإعطاء الحقيقة مصحوبة بالدليل.',
            'المحسنات اللفظية والمعنوية وأثرها الموسيقي والفكري.',
          ],
        ),
      ],
    ),
    const SubjectItem(
      id: 'english',
      name: 'اللغة الإنجليزية',
      icon: Icons.language_rounded,
      summary: 'قواعد اللغة الإنجليزية Grammar، المفردات Vocabulary، وتقنيات القراءة واستيعاب النصوص Reading Comprehension.',
      lessonsCount: 16,
      quizCount: 50,
      lessons: [
        SubjectLesson(
          id: 'en_1',
          title: 'Tenses and Verb Forms Mastery',
          duration: '40 mins',
          content: 'Comprehensive review of present, past, and future tenses, perfect tenses, conditional sentences (Types 0, 1, 2, 3), and passive voice.',
          bulletPoints: [
            'Past Perfect vs Past Simple in narrative timelines.',
            'Conditionals & Mixed Conditionals with real exam examples.',
            'Active to Passive transformation rules and irregular verbs.',
          ],
        ),
        SubjectLesson(
          id: 'en_2',
          title: 'Academic Writing & Essay Structure',
          duration: '30 mins',
          content: 'How to write impactful paragraphs, essay thesis statements, linking words, transition words, and formal vocabulary.',
          bulletPoints: [
            'Introduction, Body paragraphs, and Conclusion strategies.',
            'Transition markers: However, Furthermore, In addition, Consequently.',
          ],
        ),
      ],
    ),
    const SubjectItem(
      id: 'math',
      name: 'الرياضيات',
      icon: Icons.calculate_rounded,
      summary: 'الجبر، التفاضل والتكامل، الهندسة الفراغية، والمصفوفات والاحتمالات مع حلول تفصيلية للمسائل.',
      lessonsCount: 20,
      quizCount: 75,
      lessons: [
        SubjectLesson(
          id: 'ma_1',
          title: 'التفاضل والتكامل: النهايات والاشتقاق',
          duration: '50 دقيقة',
          content: 'قواعد الاشتقاق الأساسية، مشتقات الدوال المثلثية والأسية واللوغارتمية، تطبيقات القيم العظمى والصغرى ونقاط الانقلاب.',
          bulletPoints: [
            'مشتقة حاصل ضرب وقسمة دالتين وقاعدة السلسلة (Chain Rule).',
            'تطبيقات المعدلات الزمنية المرتبطة ورسم المنحنيات.',
            'التكامل غير المحدود وتطبيقات المساحات والحجوم الدورانية.',
          ],
        ),
        SubjectLesson(
          id: 'ma_2',
          title: 'الجبر الخطي والمصفوفات والمحددات',
          duration: '35 دقيقة',
          content: 'خواص المحددات، حل أنظمة المعادلات الخطية بطريقة كرامر ومقلوب المصفوفة، ومبدأ العد ونظرية ذات الحدين.',
          bulletPoints: [
            'ضرب المصفوفات وإيجاد المعكوس الضربي (Inverse Matrix).',
            'حل منظومات المعادلات بثلاثة مجاهيل.',
          ],
        ),
      ],
    ),
    const SubjectItem(
      id: 'history',
      name: 'التاريخ',
      icon: Icons.account_balance_rounded,
      summary: 'التاريخ الحديث والمعاصر، حركات التحرر الوطني، الثورات الكبرى، والأحداث الفاصلة التي شكلت العالم.',
      lessonsCount: 12,
      quizCount: 40,
      lessons: [
        SubjectLesson(
          id: 'hi_1',
          title: 'الحرب العالمية الأولى والثانية والنتائج الجيوسياسية',
          duration: '40 دقيقة',
          content: 'أسباب اندلاع الحربين العالميتين، موازين القوى، معاهدة فرساي، عصبة الأمم ثم تأسيس هيئة الأمم المتحدة وتغير الخارطة الدولية.',
          bulletPoints: [
            'الأسباب المباشرة وغير المباشرة للحربين.',
            'ظهور القطبية الثنائية (الولايات المتحدة والاتحاد السوفيتي).',
            'آثار الحرب الاقتصادية والسياسية على الشرق الأوسط.',
          ],
        ),
      ],
    ),
    const SubjectItem(
      id: 'geography',
      name: 'الجغرافيا',
      icon: Icons.public_rounded,
      summary: 'الجغرافيا الطبيعية، التضاريس، المناخ، والجغرافيا البشرية والاقتصادية وتوزيع الموارد والسكان.',
      lessonsCount: 12,
      quizCount: 35,
      lessons: [
        SubjectLesson(
          id: 'geo_1',
          title: 'الجغرافيا الطبيعية: التضاريس والمناخ والتغير المناخي',
          duration: '35 دقيقة',
          content: 'العوامل المشكلة لسطح الأرض (الداخلية والخارجية)، الأقاليم المناخية والنباتية، وظاهرة الاحتباس الحراري وتأثيرها على الأمن المائي والغذائي.',
          bulletPoints: [
            'الالتواءات والانكسارات والبراكين والزلازل.',
            'عوامل التعرية الهوائية والمائية ودورها في تشكيل التضاريس.',
            'الأقاليم المناخية الكبرى وأثرها على توزيع السكان.',
          ],
        ),
      ],
    ),
    const SubjectItem(
      id: 'physics',
      name: 'الفيزياء',
      icon: Icons.offline_bolt_rounded,
      summary: 'الميكانيكا الكلاسيكية، الكهرباء والمغناطيسية، الضوء والأمواج، ومبادئ الفيزياء الحديثة والنووية.',
      lessonsCount: 15,
      quizCount: 55,
      lessons: [
        SubjectLesson(
          id: 'phy_1',
          title: 'الكهرباء والتيار المستمر وقوانين كيرشوف',
          duration: '45 دقيقة',
          content: 'قانون أوم، توصيل المقاومات على التوالي والتوازي، القوة الدافعة الكهربائية وقوانين كيرشوف لتحليل الدوائر المعقدة.',
          bulletPoints: [
            'حساب المقاومة المكافئة وفرق الجهد وشدة التيار.',
            'قانون كيرشوف الأول (حفظ الشحنة) والثاني (حفظ الطاقة).',
          ],
        ),
      ],
    ),
    const SubjectItem(
      id: 'chemistry',
      name: 'الكيمياء',
      icon: Icons.science_rounded,
      summary: 'الكيمياء العضوية، الاتزان الكيميائي، الكيمياء الكهربية، والجدول الدوري والروابط الكيميائية.',
      lessonsCount: 14,
      quizCount: 50,
      lessons: [
        SubjectLesson(
          id: 'ch_1',
          title: 'الكيمياء العضوية: الهيدروكربونات ومشتقاتها',
          duration: '45 دقيقة',
          content: 'الألكانات والألكينات والألكاينات، تسمية المركبات حسب نظام الأيوباك (IUPAC)، والتفاعلات الكيميائية الأساسية كالاستبدال والإضافة.',
          bulletPoints: [
            'الصيغ الجزيئية والبنائية والمتشابهات الجزيئية (Isomerism).',
            'تفاعلات البلمرة والأكسدة والاختزال في المركبات العضوية.',
          ],
        ),
      ],
    ),
  ];
}
