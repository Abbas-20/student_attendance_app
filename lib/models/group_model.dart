class GroupModel {
  int id;
  String name;
  int sectionId;

  GroupModel({
    required this.id,
    required this.name,
    required this.sectionId,
  });

  static GroupModel fromMap(Map<String, dynamic> map) {
    return GroupModel(
      id: map['id'],
      name: map['name'],
      sectionId: map['section_id'],
    );
  }
}
