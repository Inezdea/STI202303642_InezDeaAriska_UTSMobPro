// ignore_for_file: unused_import

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_event_planner/data/models/event_model.dart';
import 'package:my_event_planner/logic/event_provider.dart';
import 'package:my_event_planner/ui/screens/detail_screen.dart';

class MediaScreen extends ConsumerWidget {
  const MediaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ambil semua event dan filter yang punya media
    final mediaEvents = ref
        .watch(eventListProvider)
        .where((event) =>
            (event.imagePath != null && event.imagePath!.isNotEmpty) ||
            (event.videoPath != null && event.videoPath!.isNotEmpty))
        .toList();

    if (mediaEvents.isEmpty) {
      return Center(
        child: Text(
          'Tidak ada media yang ditemukan.',
          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // 3 kolom
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: mediaEvents.length,
      itemBuilder: (context, index) {
        final event = mediaEvents[index];
        final bool isImage =
            event.imagePath != null && event.imagePath!.isNotEmpty;

        return InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => DetailScreen(eventId: event.id),
              ),
            );
          },
          child: GridTile(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[200],
              ),
              child: isImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(event.imagePath!),
                        fit: BoxFit.cover,
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.black,
                      ),
                      child: const Icon(
                        Icons.videocam,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
