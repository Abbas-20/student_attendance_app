import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/group_model.dart';
import '../../models/section_model.dart';
import '../../models/subject_model.dart';
import '../../models/user_model.dart';
import '../../services/lecture_service.dart';
import '../../widgets/home_app_bar.dart';
import 'active_lecture_screen.dart';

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
  LectureService lectureService = LectureService();

  List<SubjectModel> subjects = [];
  List<SectionModel> sections = [];
  List<GroupModel> groups = [];

  SubjectModel? selectedSubject;
  SectionModel? selectedSection;
  GroupModel? selectedGroup;
  String lectureType = 'theoretical'; // theoretical (نظري) أو practical (عملي)

  String errorMessage = '';
  bool isLoadingData = true;
  bool isLoadingGroups = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    setState(() {
      isLoadingData = true;
      errorMessage = '';
    });

    try {
      List<SubjectModel> fetchedSubjects =
          await lectureService.getTeacherSubjects(widget.teacher.id);
      List<SectionModel> fetchedSections = await lectureService.getSections();

      if (!mounted) return;
      setState(() {
        subjects = fetchedSubjects;
        sections = fetchedSections;
        selectedSubject = subjects.isNotEmpty ? subjects.first : null;
        selectedSection = sections.isNotEmpty ? sections.first : null;
        if (selectedSubject != null) {
          lectureType = selectedSubject!.subjectType;
        }
        isLoadingData = false;
      });

      if (lectureType == 'practical' && selectedSection != null) {
        await loadGroups(selectedSection!.id);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoadingData = false;
        errorMessage = 'تعذر تحميل المواد والشعب: $e';
      });
    }
  }

  Future<void> loadGroups(int sectionId) async {
    setState(() {
      isLoadingGroups = true;
      groups = [];
      selectedGroup = null;
    });

    try {
      List<GroupModel> fetchedGroups =
          await lectureService.getGroups(sectionId);
      if (!mounted) return;
      setState(() {
        groups = fetchedGroups;
        selectedGroup = groups.isNotEmpty ? groups.first : null;
        isLoadingGroups = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoadingGroups = false;
        errorMessage = 'تعذر تحميل الكروبات: $e';
      });
    }
  }

  Future<void> openLecture() async {
    if (isSaving) return;

    String title = titleController.text.trim();

    if (selectedSubject == null || selectedSection == null) {
      setState(() {
        errorMessage = 'يرجى اختيار المادة والشعبة';
      });
      return;
    }

    if (lectureType == 'practical' && selectedGroup == null) {
      setState(() {
        errorMessage = 'يرجى اختيار الكروب (Group) للمادة العملية';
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
      isSaving = true;
      errorMessage = '';
    });

    try {
      int? chosenGroupId =
          lectureType == 'practical' ? selectedGroup?.id : null;
      String? chosenGroupName =
          lectureType == 'practical' ? selectedGroup?.name : null;

      var lecture = await lectureService.openLecture(
        title: title,
        subjectId: selectedSubject!.id,
        teacherId: widget.teacher.id,
        sectionId: selectedSection!.id,
        groupId: chosenGroupId,
      );

      if (!mounted) return;
      setState(() {
        isSaving = false;
      });
      titleController.clear();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return ActiveLectureScreen(
              lecture: lecture,
              subjectName: selectedSubject!.name,
              sectionName: selectedSection!.name,
              groupName: chosenGroupName,
            );
          },
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isSaving = false;
        errorMessage = 'تعذر فتح المحاضرة: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: buildHomeAppBar(context, 'فتح محاضرة جديدة'),
      body: SafeArea(
        child: isLoadingData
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
                        child: subjects.isEmpty
                            ? Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Text(
                                  'لا توجد مواد مسجلة لهذا الأستاذ',
                                  style: TextStyle(color: AppColors.textSub),
                                ),
                              )
                            : DropdownButton<SubjectModel>(
                                value: selectedSubject,
                                isExpanded: true,
                                underline: SizedBox(),
                                items: subjects.map((subject) {
                                  return DropdownMenuItem<SubjectModel>(
                                    value: subject,
                                    child: Text(
                                      '${subject.name} (${subject.code})',
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    selectedSubject = value;
                                    lectureType = value.subjectType;
                                    if (lectureType != 'practical') {
                                      selectedGroup = null;
                                    }
                                  });
                                  if (lectureType == 'practical' &&
                                      selectedSection != null) {
                                    loadGroups(selectedSection!.id);
                                  }
                                },
                              ),
                      ),
                    ),

                    SizedBox(height: 16),

                    // تحديد نوع المحاضرة: نظري أو عملي
                    Text(
                      'نوع المحاضرة',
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
                        child: DropdownButton<String>(
                          value: lectureType,
                          isExpanded: true,
                          underline: SizedBox(),
                          items: [
                            DropdownMenuItem(
                              value: 'theoretical',
                              child: Text('نظري'),
                            ),
                            DropdownMenuItem(
                              value: 'practical',
                              child: Text('عملي'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              lectureType = value;
                              if (lectureType != 'practical') {
                                selectedGroup = null;
                              }
                            });
                            if (lectureType == 'practical' &&
                                selectedSection != null) {
                              loadGroups(selectedSection!.id);
                            }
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
                        child: sections.isEmpty
                            ? Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Text(
                                  'لا توجد شعب مسجلة',
                                  style: TextStyle(color: AppColors.textSub),
                                ),
                              )
                            : DropdownButton<SectionModel>(
                                value: selectedSection,
                                isExpanded: true,
                                underline: SizedBox(),
                                items: sections.map((section) {
                                  return DropdownMenuItem<SectionModel>(
                                    value: section,
                                    child: Text(
                                      '${section.name} - المرحلة ${section.stage}',
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    selectedSection = value;
                                  });
                                  if (lectureType == 'practical') {
                                    loadGroups(value.id);
                                  }
                                },
                              ),
                      ),
                    ),

                    // اختيار الكروب (يظهر فقط إذا كانت المحاضرة عملي)
                    if (lectureType == 'practical') ...[
                      SizedBox(height: 16),
                      Text(
                        'الكروب (Group)',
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
                          child: isLoadingGroups
                              ? Padding(
                                  padding: EdgeInsets.symmetric(vertical: 14),
                                  child: Text(
                                    'جاري تحميل الكروبات...',
                                    style: TextStyle(color: AppColors.textSub),
                                  ),
                                )
                              : groups.isEmpty
                                  ? Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 14),
                                      child: Text(
                                        'لا توجد كروبات مسجلة لهذه الشعبة',
                                        style:
                                            TextStyle(color: AppColors.textSub),
                                      ),
                                    )
                                  : DropdownButton<GroupModel>(
                                      value: selectedGroup,
                                      isExpanded: true,
                                      underline: SizedBox(),
                                      items: groups.map((group) {
                                        return DropdownMenuItem<GroupModel>(
                                          value: group,
                                          child: Text(group.name),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          selectedGroup = value;
                                        });
                                      },
                                    ),
                        ),
                      ),
                    ],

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
                          onPressed: isSaving ? null : openLecture,
                          child: Padding(
                            padding: EdgeInsets.all(10),
                            child: isSaving
                                ? SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Text(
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
