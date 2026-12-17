import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/section_model.dart';
import '../../models/subject_model.dart';
import '../../models/user_model.dart';
import '../../services/supabase_config.dart';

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

  List<SubjectModel> subjects = [];
  List<SectionModel> sections = [];

  SubjectModel? selectedSubject;
  SectionModel? selectedSection;

  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    try {
      // TODO: سيتم نقل هذا الاستعلام إلى LectureService في المهمة 2
      var subjectsData = await SupabaseConfig.getClient()
          .from('subjects')
          .select()
          .eq('teacher_id', widget.teacher.id);

      var sectionsData = await SupabaseConfig.getClient()
          .from('sections')
          .select();

      List<SubjectModel> loadedSubjects = [];
      for (var item in subjectsData) {
        loadedSubjects.add(SubjectModel.fromMap(item));
      }

      List<SectionModel> loadedSections = [];
      for (var item in sectionsData) {
        loadedSections.add(SectionModel.fromMap(item));
      }

      setState(() {
        subjects = loadedSubjects;
        sections = loadedSections;
        if (subjects.isNotEmpty) {
          selectedSubject = subjects[0];
        }
        if (sections.isNotEmpty) {
          selectedSection = sections[0];
        }
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'حدث خطأ أثناء تحميل المواد والشعب';
        isLoading = false;
      });
    }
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

    // TODO: سيتم الربط مع LectureService.openLecture والانتقال إلى ActiveLectureScreen بعد دمج المهمة 1 و 2
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'جاهز لفتح المحاضرة: $title (${selectedSubject!.name} - ${selectedSection!.name})',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text('فتح محاضرة جديدة'),
      ),
      body: SafeArea(
        child: isLoading
            ? Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : SingleChildScrollView(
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
                          hint: Text('اختر المادة'),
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
                          hint: Text('اختر الشعبة'),
                          items: sections.map((section) {
                            return DropdownMenuItem<SectionModel>(
                              value: section,
                              child: Text(
                                '${section.name} - المرحلة ${section.stage}',
                              ),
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
