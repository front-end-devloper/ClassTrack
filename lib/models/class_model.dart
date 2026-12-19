class ClassModel {
  final String id;
  final String name;
  final String teacherID;
  final String semester;
  final String joinCode;

  ClassModel({
    required this.id,
    required this.name,
    required this.teacherID,
    required this.semester,
    required this.joinCode,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'teacherID': teacherID,
      'semester': semester,
      'joinCode': joinCode,
    };
  }

  factory ClassModel.fromMap(String id, Map<String, dynamic> data) {
    return ClassModel(
      id: id,
      name: data['name'] ?? '',
      teacherID: data['teacherID'] ?? '',
      semester: data['semester'] ?? '',
      joinCode: data['joinCode'] ?? '',
    );
  }
}
