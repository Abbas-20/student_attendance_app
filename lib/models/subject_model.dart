class SubjectModel {
  int id;
  String name;
  String code;
  String subjectType;
  int absenceLimit;
  int teacherId;

  SubjectModel({
    required this.id,
    required this.name,
    required this.code,
    required this.subjectType,
    required this.absenceLimit,
    required this.teacherId,
  });

  static SubjectModel fromMap(Map<String, dynamic> map) {
    return SubjectModel(
      id: map['id'],
      name: map['name'],
      code: map['code'],
      subjectType: map['subject_type'],
      absenceLimit: map['absence_limit'],
      teacherId: map['teacher_id'],
    );
  }
}
