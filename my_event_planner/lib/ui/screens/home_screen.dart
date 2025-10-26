import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:my_event_planner/data/models/event_model.dart';
import 'package:my_event_planner/logic/event_provider.dart';
import 'package:my_event_planner/ui/screens/add_edit_screen.dart';
import 'package:my_event_planner/ui/screens/detail_screen.dart';
import 'dart:io'; // Untuk menampilkan file gambar

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventList = ref.watch(filteredEventListProvider);

    // Sortir event berdasarkan tanggal terbaru
    eventList.sort((a, b) => b.eventDate.compareTo(a.eventDate));

    return Column(
      children: [
        const CategoryFilterBar(),
        Expanded(
          child: eventList.isEmpty
              ? Center(
                  child: Text(
                    'Belum ada event.\nCoba tambahkan satu!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: eventList.length,
                  itemBuilder: (context, index) {
                    final event = eventList[index];
                    return EventListItem(event: event);
                  },
                ),
        ),
      ],
    );
  }
}

// Widget untuk filter kategori
class CategoryFilterBar extends ConsumerWidget {
  const CategoryFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(categoryFilterProvider);

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          // Filter "Semua"
          ChoiceChip(
            label: const Text('Semua'),
            selected: selectedCategory == null,
            onSelected: (selected) {
              ref.read(categoryFilterProvider.notifier).state = null;
            },
            selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
            labelStyle: TextStyle(
              color: selectedCategory == null
                  ? Theme.of(context).primaryColor
                  : Colors.black87,
            ),
          ),
          const SizedBox(width: 8),
          // Filter Kategori
          ...EventCategory.values.map((category) {
            final isSelected = selectedCategory == category;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ChoiceChip(
                label: Text(category.displayName),
                selected: isSelected,
                onSelected: (selected) {
                  ref.read(categoryFilterProvider.notifier).state = category;
                },
                selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: isSelected
                      ? Theme.of(context).primaryColor
                      : Colors.black87,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// Widget untuk satu item di list
class EventListItem extends ConsumerWidget {
  final EventModel event;
  const EventListItem({super.key, required this.event});

  void _deleteEvent(BuildContext context, WidgetRef ref) {
    // Tampilkan dialog konfirmasi
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Event'),
        content: Text('Anda yakin ingin menghapus "${event.title}"?'),
        actions: [
          TextButton(
            child: const Text('Batal'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
            onPressed: () {
              ref.read(eventListProvider.notifier).deleteEvent(event.id);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Event berhasil dihapus'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _editEvent(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddEditScreen(eventToEdit: event),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasImage = event.imagePath != null && event.imagePath!.isNotEmpty;
    final hasVideo = event.videoPath != null && event.videoPath!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => DetailScreen(eventId: event.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Thumbnail Media
              if (hasImage || hasVideo)
                Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[200],
                  ),
                  child: hasImage
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(event.imagePath!),
                            fit: BoxFit.cover,
                            width: 80,
                            height: 80,
                          ),
                        )
                      : (hasVideo
                          ? Icon(Icons.videocam,
                              size: 40, color: Colors.grey[700])
                          : Icon(Icons.event,
                              size: 40, color: Colors.grey[700])),
                ),

              // Info Event
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('EEE, d MMM yyyy • HH:mm')
                          .format(event.eventDate),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Chip(
                      label: Text(event.category.displayName),
                      padding: EdgeInsets.zero,
                      labelStyle: TextStyle(fontSize: 12),
                      backgroundColor:
                          Theme.of(context).primaryColor.withOpacity(0.1),
                    ),
                  ],
                ),
              ),

              // Tombol 3 titik (Edit/Hapus)
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _editEvent(context);
                  } else if (value == 'delete') {
                    _deleteEvent(context, ref);
                  }
                },
                itemBuilder: (BuildContext context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 20),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Hapus', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
