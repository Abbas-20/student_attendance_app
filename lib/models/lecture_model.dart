class LectureModel {
  int id;
  String title;
  bool isActive;
  int subjectId;
  int teacherId;
  int sectionId;
  int? groupId;

  LectureModel({
    required this.id,
    required this.title,
    required this.isActive,
    required this.subjectId,
    required this.teacherId,
    required this.sectionId,
    this.groupId,
  });

  static LectureModel fromMap(Map<String, dynamic> map) {
    return LectureModel(
      id: map['id'],
      title: map['title'],
      isActive: map['is_active'],
      subjectId: map['subject_id'],
      teacherId: map['teacher_id'],
      sectionId: map['section_id'],
      groupId: map['group_id'],
    );
  }
}
