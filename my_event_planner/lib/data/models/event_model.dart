// ignore_for_file: unreachable_switch_default

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

// PENTING: Baris ini wajib ada agar build_runner bisa bekerja
part 'event_model.g.dart';

@HiveType(typeId: 1)
enum EventCategory {
  @HiveField(0)
  wedding,
  @HiveField(1)
  birthday,
  @HiveField(2)
  workshop,
  @HiveField(3)
  entertainment,
  @HiveField(4)
  study,
}

// Helper untuk menampilkan nama kategori
extension EventCategoryExtension on EventCategory {
  String get displayName {
    switch (this) {
      case EventCategory.wedding:
        return 'Wedding';
      case EventCategory.birthday:
        return 'Birthday';
      case EventCategory.workshop:
        return 'Workshop';
      case EventCategory.entertainment:
        return 'Entertainment';
      case EventCategory.study:
        return 'Study';
      default:
        return '';
    }
  }
}

@HiveType(typeId: 0)
class EventModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String notes;

  @HiveField(3)
  DateTime eventDate;

  @HiveField(4)
  EventCategory category;

  @HiveField(5)
  String? imagePath;

  @HiveField(6)
  String? videoPath;

  EventModel({
    required this.title,
    required this.notes,
    required this.eventDate,
    required this.category,
    this.imagePath,
    this.videoPath,
  }) : id = const Uuid().v4();
}
