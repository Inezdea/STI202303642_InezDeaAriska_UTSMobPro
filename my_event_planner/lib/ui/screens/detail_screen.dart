import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:my_event_planner/data/models/event_model.dart';
import 'package:my_event_planner/logic/event_provider.dart';
import 'package:video_player/video_player.dart';

class DetailScreen extends ConsumerStatefulWidget {
  final String eventId;

  const DetailScreen({super.key, required this.eventId});

  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen> {
  VideoPlayerController? _videoController;

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _initializeVideoPlayer(String videoPath) {
    _videoController = VideoPlayerController.file(File(videoPath))
      ..initialize().then((_) {
        // Pastikan widget di-build ulang setelah inisialisasi
        setState(() {});
        _videoController?.play();
      });
  }

  @override
  Widget build(BuildContext context) {
    // Dapatkan event berdasarkan ID.
    // Ini mungkin gagal jika event dihapus saat layar ini terbuka.
    // Sebaiknya, kita watch list dan find.
    final event = ref.watch(eventListProvider).firstWhere(
          (e) => e.id == widget.eventId,
          orElse: () => EventModel(
            // Fallback object, seharusnya tidak terjadi
            title: "Event Tidak Ditemukan",
            notes: "",
            eventDate: DateTime.now(),
            category: EventCategory.study,
          ),
        );

    // Inisialisasi video player jika ada path video dan controller belum dibuat
    if (event.videoPath != null && _videoController == null) {
      _initializeVideoPlayer(event.videoPath!);
    }

    final bool hasImage =
        event.imagePath != null && event.imagePath!.isNotEmpty;
    final bool hasVideo =
        event.videoPath != null && event.videoPath!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Media (Gambar atau Video)
            if (hasImage)
              Image.file(
                File(event.imagePath!),
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
              )
            else if (hasVideo &&
                _videoController != null &&
                _videoController!.value.isInitialized)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _videoController!.value.isPlaying
                        ? _videoController!.pause()
                        : _videoController!.play();
                  });
                },
                child: AspectRatio(
                  aspectRatio: _videoController!.value.aspectRatio,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoPlayer(_videoController!),
                      if (!_videoController!.value.isPlaying)
                        Icon(Icons.play_arrow,
                            size: 60, color: Colors.white.withOpacity(0.7)),
                    ],
                  ),
                ),
              )
            else if (hasVideo)
              Container(
                // Placeholder saat video loading
                height: 250,
                color: Colors.black,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),

            // Konten Teks
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Tanggal & Kategori
                  _buildInfoRow(
                    context,
                    icon: Icons.calendar_today,
                    text: DateFormat('EEE, d MMM yyyy, HH:mm')
                        .format(event.eventDate),
                  ),
                  const SizedBox(height: 10),
                  _buildInfoRow(
                    context,
                    icon: Icons.category,
                    text: event.category.displayName,
                  ),
                  const Divider(height: 32),

                  // Catatan
                  Text(
                    'Catatan:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.notes.isNotEmpty
                        ? event.notes
                        : '(Tidak ada catatan)',
                    style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: event.notes.isNotEmpty
                            ? Colors.black87
                            : Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context,
      {required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }
}
