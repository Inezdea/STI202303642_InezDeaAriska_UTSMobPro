// ignore_for_file: unused_element_parameter

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:my_event_planner/data/models/event_model.dart';
import 'package:my_event_planner/logic/event_provider.dart';

class AddEditScreen extends ConsumerStatefulWidget {
  final EventModel? eventToEdit;

  const AddEditScreen({super.key, this.eventToEdit});

  bool get isEditing => eventToEdit != null;

  @override
  ConsumerState<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends ConsumerState<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _notesController;

  DateTime _selectedDate = DateTime.now();
  EventCategory _selectedCategory = EventCategory.study;
  String? _pickedImagePath;
  String? _pickedVideoPath;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final event = widget.eventToEdit;
    _titleController = TextEditingController(text: event?.title ?? '');
    _notesController = TextEditingController(text: event?.notes ?? '');
    _selectedDate = event?.eventDate ?? DateTime.now();
    _selectedCategory = event?.category ?? EventCategory.study;
    _pickedImagePath = event?.imagePath;
    _pickedVideoPath = event?.videoPath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );
    if (time == null) return;

    setState(() {
      _selectedDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _pickMedia(ImageSource source,
      {bool isVideo = false, bool isCamera = false}) async {
    XFile? pickedFile;
    try {
      if (isVideo) {
        pickedFile = await _picker.pickVideo(source: source);
      } else {
        pickedFile = await _picker.pickImage(source: source);
      }

      if (pickedFile != null) {
        setState(() {
          if (isVideo) {
            _pickedVideoPath = pickedFile!.path;
            _pickedImagePath = null; // Hanya satu media
          } else {
            _pickedImagePath = pickedFile!.path;
            _pickedVideoPath = null; // Hanya satu media
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil media: $e')),
      );
    }
  }

  void _showMediaPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih Foto dari Galeri'),
              onTap: () {
                _pickMedia(ImageSource.gallery, isVideo: false);
                Navigator.of(ctx).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Pilih Video dari Galeri'),
              onTap: () {
                _pickMedia(ImageSource.gallery, isVideo: true);
                Navigator.of(ctx).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Ambil Foto (Kamera)'),
              onTap: () {
                _pickMedia(ImageSource.camera, isVideo: false);
                Navigator.of(ctx).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Rekam Video (Kamera)'),
              onTap: () {
                _pickMedia(ImageSource.camera, isVideo: true);
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final newEvent = EventModel(
        title: _titleController.text,
        notes: _notesController.text,
        eventDate: _selectedDate,
        category: _selectedCategory,
        imagePath: _pickedImagePath,
        videoPath: _pickedVideoPath,
      );

      final notifier = ref.read(eventListProvider.notifier);
      if (widget.isEditing) {
        // Update event
        final updatedEvent = widget.eventToEdit!
          ..title = newEvent.title
          ..notes = newEvent.notes
          ..eventDate = newEvent.eventDate
          ..category = newEvent.category
          ..imagePath = newEvent.imagePath
          ..videoPath = newEvent.videoPath;
        notifier.updateEvent(updatedEvent);
      } else {
        // Add event baru
        notifier.addEvent(newEvent);
      }

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Event' : 'Tambah Event Baru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _submitForm,
            tooltip: 'Simpan',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Preview Media
              _buildMediaPreview(),
              const SizedBox(height: 16),

              // Judul
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Event',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Catatan
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 16),

              // Kategori
              DropdownButtonFormField<EventCategory>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: EventCategory.values
                    .map((category) => DropdownMenuItem(
                          value: category,
                          child: Text(category.displayName),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              // Tanggal & Waktu
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey[400]!),
                ),
                leading: const Icon(Icons.calendar_today),
                title: const Text('Tanggal & Waktu Event'),
                subtitle: Text(
                  DateFormat('EEE, d MMM yyyy, HH:mm').format(_selectedDate),
                ),
                trailing: const Icon(Icons.arrow_drop_down),
                onTap: _pickDate,
              ),
              const SizedBox(height: 24),

              // Tombol Media
              ElevatedButton.icon(
                icon: const Icon(Icons.perm_media),
                label: const Text('Sisipkan Foto / Video'),
                onPressed: _showMediaPickerOptions,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaPreview() {
    if (_pickedImagePath != null) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(_pickedImagePath!),
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    if (_pickedVideoPath != null) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
          color: Colors.black,
        ),
        child: const Center(
          child: Icon(Icons.videocam, color: Colors.white, size: 60),
        ),
      );
    }
    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[100],
      ),
      child: Center(
        child: Text(
          'Preview Media',
          style: TextStyle(color: Colors.grey[600]),
        ),
      ),
    );
  }
}
