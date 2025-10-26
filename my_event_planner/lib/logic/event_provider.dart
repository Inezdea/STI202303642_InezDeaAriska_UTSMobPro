import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_event_planner/data/models/event_model.dart';

// State Notifier untuk mengelola list event
class EventListNotifier extends StateNotifier<List<EventModel>> {
  final Box<EventModel> _eventBox;

  EventListNotifier(this._eventBox) : super([]) {
    // Muat semua event dari Hive saat notifier diinisialisasi
    loadEvents();
  }

  void loadEvents() {
    state = _eventBox.values.toList();
  }

  Future<void> addEvent(EventModel event) async {
    // Simpan ke Hive (key adalah id)
    await _eventBox.put(event.id, event);
    // Update state
    loadEvents();
  }

  Future<void> updateEvent(EventModel event) async {
    // Hive otomatis update jika key (id) sudah ada
    await _eventBox.put(event.id, event);
    loadEvents();
  }

  Future<void> deleteEvent(String id) async {
    await _eventBox.delete(id);
    loadEvents();
  }
}

// Provider untuk Box Hive
final eventBoxProvider = Provider<Box<EventModel>>((ref) {
  return Hive.box<EventModel>('events');
});

// Provider untuk Notifier
final eventListProvider =
    StateNotifierProvider<EventListNotifier, List<EventModel>>((ref) {
  final box = ref.watch(eventBoxProvider);
  return EventListNotifier(box);
});

// Provider untuk filter kategori
final categoryFilterProvider = StateProvider<EventCategory?>((ref) => null);

// Provider untuk event yang sudah difilter
final filteredEventListProvider = Provider<List<EventModel>>((ref) {
  final allEvents = ref.watch(eventListProvider);
  final filter = ref.watch(categoryFilterProvider);

  if (filter == null) {
    return allEvents;
  }
  return allEvents.where((event) => event.category == filter).toList();
});
