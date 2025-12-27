class FileModel {
  final int id;
  final String name;
  final String type;
  final dynamic analysis;

  FileModel({
    required this.id,
    required this.name,
    required this.type,
    this.analysis,
  });

  factory FileModel.fromJson(Map<String, dynamic> json) {
    return FileModel(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      analysis: json['analysis'],
    );
  }
}
