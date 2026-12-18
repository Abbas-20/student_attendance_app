import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/section_model.dart';
import '../../models/subject_model.dart';
import '../../models/user_model.dart';
import '../../widgets/home_app_bar.dart';

class OpenLectureScreen extends StatefulWidget {
  final UserModel teacher;

  OpenLectureScreen({required this.teacher});

  @override
  State<OpenLectureScreen> createState() {
    return _OpenLectureScreenState();
  }
}

class _OpenLectureScreenState extends State<OpenLectureScreen> {
  TextEditingController titleController = TextEditingController();

  // بيانات مؤقتة للواجهة — سيتم ربطها بـ LectureService في المهمة 2
  List<SubjectModel> subjects = [
    SubjectModel(
      id: 1,
      name: 'قواعد البيانات',
      code: 'CS401',
      subjectType: 'theoretical',
      absenceLimit: 3,
      teacherId: 1,
    ),
  ];

  List<SectionModel> sections = [
    SectionModel(id: 1, name: 'شعبة A', stage: 4),
  ];

  SubjectModel? selectedSubject;
  SectionModel? selectedSection;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    selectedSubject = subjects[0];
    selectedSection = sections[0];
  }

  void openLecture() {
    String title = titleController.text.trim();

    if (selectedSubject == null || selectedSection == null) {
      setState(() {
        errorMessage = 'يرجى اختيار المادة والشعبة';
      });
      return;
    }

    if (title.isEmpty) {
      setState(() {
        errorMessage = 'يرجى كتابة عنوان المحاضرة';
      });
      return;
    }

    setState(() {
      errorMessage = '';
    });

    // سيتم الربط هنا مع LectureService (المهمة 2) و ActiveLectureScreen (المهمة 1)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم تجهيز المحاضرة: $title (${selectedSubject!.name} - ${selectedSection!.name})',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: buildHomeAppBar(context, 'فتح محاضرة جديدة'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // اختيار المادة
              Text(
                'المادة الدراسية',
                style: TextStyle(
                  color: AppColors.textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: DropdownButton<SubjectModel>(
                    value: selectedSubject,
                    isExpanded: true,
                    underline: SizedBox(),
                    items: subjects.map((subject) {
                      return DropdownMenuItem<SubjectModel>(
                        value: subject,
                        child: Text('${subject.name} (${subject.code})'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSubject = value;
                      });
                    },
                  ),
                ),
              ),

              SizedBox(height: 16),

              // اختيار الشعبة
              Text(
                'الشعبة',
                style: TextStyle(
                  color: AppColors.textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: DropdownButton<SectionModel>(
                    value: selectedSection,
                    isExpanded: true,
                    underline: SizedBox(),
                    items: sections.map((section) {
                      return DropdownMenuItem<SectionModel>(
                        value: section,
                        child: Text('${section.name} - المرحلة ${section.stage}'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSection = value;
                      });
                    },
                  ),
                ),
              ),

              SizedBox(height: 16),

              // عنوان المحاضرة
              Text(
                'عنوان المحاضرة',
                style: TextStyle(
                  color: AppColors.textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      hintText: 'مثال: المحاضرة الأولى - مقدمة في SQL',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 12),

              // رسالة الخطأ
              if (errorMessage.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    errorMessage,
                    style: TextStyle(
                      color: AppColors.danger,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              SizedBox(height: 10),

              // زر فتح المحاضرة
              Card(
                color: AppColors.primary,
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      openLecture();
                    },
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: Text(
                        'فتح المحاضرة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
}
