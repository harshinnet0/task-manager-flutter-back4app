import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

class TaskModel {
  String id;
  String title;
  String description;
  DateTime createdAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
  });

  // Convert from ParseObject to TaskModel
  factory TaskModel.fromParse(ParseObject object) {
    return TaskModel(
      id: object.objectId!,
      title: object.get<String>('title') ?? '',
      description: object.get<String>('description') ?? '',
      createdAt: object.createdAt ?? DateTime.now(),
    );
  }
}
