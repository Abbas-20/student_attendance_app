import '../models/group_model.dart';
import '../models/lecture_model.dart';
import '../models/section_model.dart';
import '../models/subject_model.dart';
import '../models/user_model.dart';
import 'supabase_config.dart';

class LectureService {
  // 1. جلب مواد الأستاذ من جدول subjects
  Future<List<SubjectModel>> getTeacherSubjects(int teacherId) async {
    var data = await SupabaseConfig.getClient()
        .from('subjects')
        .select()
        .eq('teacher_id', teacherId);

    List<SubjectModel> subjects = [];
    for (var item in data) {
      subjects.add(SubjectModel.fromMap(item));
    }
    return subjects;
  }

  // 2. جلب الشعب من جدول sections
  Future<List<SectionModel>> getSections() async {
    var data = await SupabaseConfig.getClient()
        .from('sections')
        .select()
        .order('stage')
        .order('name');

    List<SectionModel> sections = [];
    for (var item in data) {
      sections.add(SectionModel.fromMap(item));
    }
    return sections;
  }

  // 2.5 جلب الكروبات الخاصة بشعبة معينة من جدول groups (للمواد العملية)
  Future<List<GroupModel>> getGroups(int sectionId) async {
    var data = await SupabaseConfig.getClient()
        .from('groups')
        .select()
        .eq('section_id', sectionId)
        .order('name');

    List<GroupModel> groups = [];
    for (var item in data) {
      groups.add(GroupModel.fromMap(item));
    }
    return groups;
  }

  // 3. حفظ المحاضرة الجديدة بجدول lectures بحالة مفتوحة (is_active = true)
  Future<LectureModel> openLecture({
    required String title,
    required int subjectId,
    required int teacherId,
    required int sectionId,
    int? groupId,
  }) async {
    var data = await SupabaseConfig.getClient()
        .from('lectures')
        .insert({
          'title': title,
          'is_active': true,
          'subject_id': subjectId,
          'teacher_id': teacherId,
          'section_id': sectionId,
          'group_id': groupId,
        })
        .select()
        .single();

    return LectureModel.fromMap(data);
  }

  // 4. حفظ رمز الـ QR الجديد بجدول lecture_qr_tokens (صالح 30 ثانية)
  Future<void> saveQrToken({
    required int lectureId,
    required String token,
  }) async {
    DateTime expiresAt = DateTime.now().toUtc().add(Duration(seconds: 30));

    await SupabaseConfig.getClient().from('lecture_qr_tokens').insert({
      'lecture_id': lectureId,
      'secret_code': token,
      'expires_at': expiresAt.toIso8601String(),
    });
  }

  // 5. جلب طلاب الشعبة المختارة (أو الكروب المختار في العملي) من student_sections و users
  Future<List<UserModel>> getSectionStudents(
    int sectionId, {
    int? groupId,
  }) async {
    var query = SupabaseConfig.getClient()
        .from('student_sections')
        .select('student_id')
        .eq('section_id', sectionId);

    if (groupId != null) {
      query = query.eq('group_id', groupId);
    }

    var sectionRows = await query;

    List<int> studentIds = [];
    for (var row in sectionRows) {
      studentIds.add(row['student_id']);
    }

    if (studentIds.isEmpty) {
      return [];
    }

    var usersData = await SupabaseConfig.getClient()
        .from('users')
        .select()
        .inFilter('id', studentIds)
        .eq('role', 'student');

    List<UserModel> students = [];
    for (var item in usersData) {
      students.add(UserModel.fromMap(item));
    }
    return students;
  }

  // 6. دالة إغلاق المحاضرة (is_active = false)
  Future<void> closeLecture(int lectureId) async {
    await SupabaseConfig.getClient()
        .from('lectures')
        .update({'is_active': false})
        .eq('id', lectureId);
  }
}
