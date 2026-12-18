class SectionModel {
  int id;
  String name;
  int stage;

  SectionModel({
    required this.id,
    required this.name,
    required this.stage
  });

  static SectionModel fromMap(Map<String,dynamic> map){
    return SectionModel(
      id:map['id'],
      name:map['name'],
      stage:map['stage']
    );
  }
}