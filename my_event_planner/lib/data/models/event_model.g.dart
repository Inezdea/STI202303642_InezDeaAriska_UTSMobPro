// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EventModelAdapter extends TypeAdapter<EventModel> {
  @override
  final int typeId = 0;

  @override
  EventModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EventModel(
      title: fields[1] as String,
      notes: fields[2] as String,
      eventDate: fields[3] as DateTime,
      category: fields[4] as EventCategory,
      imagePath: fields[5] as String?,
      videoPath: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, EventModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.notes)
      ..writeByte(3)
      ..write(obj.eventDate)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.imagePath)
      ..writeByte(6)
      ..write(obj.videoPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EventCategoryAdapter extends TypeAdapter<EventCategory> {
  @override
  final int typeId = 1;

  @override
  EventCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return EventCategory.wedding;
      case 1:
        return EventCategory.birthday;
      case 2:
        return EventCategory.workshop;
      case 3:
        return EventCategory.entertainment;
      case 4:
        return EventCategory.study;
      default:
        return EventCategory.wedding;
    }
  }

  @override
  void write(BinaryWriter writer, EventCategory obj) {
    switch (obj) {
      case EventCategory.wedding:
        writer.writeByte(0);
        break;
      case EventCategory.birthday:
        writer.writeByte(1);
        break;
      case EventCategory.workshop:
        writer.writeByte(2);
        break;
      case EventCategory.entertainment:
        writer.writeByte(3);
        break;
      case EventCategory.study:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
