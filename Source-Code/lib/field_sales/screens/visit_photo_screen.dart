import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/visit_photo_store.dart';

class VisitPhotoScreen extends StatefulWidget {
  const VisitPhotoScreen({
    super.key,
    required this.visit,
  });

  final Visit visit;

  @override
  State<VisitPhotoScreen> createState() => _VisitPhotoScreenState();
}

class _VisitPhotoScreenState extends State<VisitPhotoScreen> {
  final _picker = ImagePicker();
  final _store = VisitPhotoStore();
  List<VisitPhoto> _photos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final photos = await _store.load();
    if (!mounted) {
      return;
    }
    setState(() {
      _photos = photos
          .where((photo) => photo.visitId == widget.visit.id)
          .toList()
        ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
      _loading = false;
    });
  }

  Future<void> _capture(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      imageQuality: 82,
      maxWidth: 1600,
    );
    if (file == null) {
      return;
    }
    final photo = VisitPhoto(
      id: 'photo-${DateTime.now().microsecondsSinceEpoch}',
      visitId: widget.visit.id,
      retailerId: widget.visit.customerId,
      filePath: file.path,
      capturedAt: DateTime.now(),
    );
    final all = await _store.load();
    await _store.save([photo, ...all]);
    if (!mounted) {
      return;
    }
    setState(() => _photos = [photo, ..._photos]);
  }

  Future<void> _editDescription(VisitPhoto photo) async {
    final controller = TextEditingController(text: photo.description);
    final description = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Photo description'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Describe the shop, display or visit evidence',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (description == null) {
      return;
    }
    final all = await _store.load();
    final updated = all
        .map(
          (item) =>
              item.id == photo.id ? item.copyWith(description: description) : item,
        )
        .toList();
    await _store.save(updated);
    if (!mounted) {
      return;
    }
    setState(
      () => _photos = _photos
          .map(
            (item) => item.id == photo.id
                ? item.copyWith(description: description)
                : item,
          )
          .toList(),
    );
  }

  Future<void> _delete(VisitPhoto photo) async {
    final all = await _store.load();
    await _store.save(all.where((item) => item.id != photo.id).toList());
    if (!mounted) {
      return;
    }
    setState(() => _photos.removeWhere((item) => item.id == photo.id));
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text('Visit photos'),
        actions: [
          IconButton(
            tooltip: 'Choose from gallery',
            onPressed: () => _capture(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
          ),
          IconButton(
            tooltip: 'Capture shop photo',
            onPressed: () => _capture(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_outlined),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.all(isWide ? 32 : 18),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF146EF5), Color(0xFF084CB4)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Document this visit',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Capture shop fronts, displays or proof of visit.',
                        style: TextStyle(color: Color(0xFFDCEAFF)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _capture(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Capture photo'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _capture(ImageSource.gallery),
                      icon: const Icon(Icons.upload_outlined),
                      label: const Text('Upload image'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                if (_photos.isEmpty)
                  const _PhotoEmpty()
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isWide ? 3 : 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: _photos.length,
                    itemBuilder: (context, index) =>
                        _PhotoCard(
                          photo: _photos[index],
                          onPreview: () => _preview(_photos[index]),
                          onDescription: () =>
                              _editDescription(_photos[index]),
                          onDelete: () => _delete(_photos[index]),
                        ),
                  ),
              ],
            ),
    );
  }

  void _preview(VisitPhoto photo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _PhotoPreview(photo: photo),
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.photo,
    required this.onPreview,
    required this.onDescription,
    required this.onDelete,
  });

  final VisitPhoto photo;
  final VoidCallback onPreview;
  final VoidCallback onDescription;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              onTap: onPreview,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: Image.file(
                  File(photo.filePath),
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${photo.capturedAt.day}/${photo.capturedAt.month}/${photo.capturedAt.year} · ${photo.capturedAt.hour}:${photo.capturedAt.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  photo.description.isEmpty
                      ? 'Add description'
                      : photo.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF102A43),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: 'Edit description',
                      onPressed: onDescription,
                      icon: const Icon(Icons.edit_outlined, size: 19),
                    ),
                    IconButton(
                      tooltip: 'Delete photo',
                      onPressed: onDelete,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 19,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.photo});

  final VisitPhoto photo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${photo.capturedAt.day}/${photo.capturedAt.month}/${photo.capturedAt.year}',
        ),
      ),
      body: InteractiveViewer(
        minScale: 0.5,
        maxScale: 4,
        child: Center(
          child: Image.file(
            File(photo.filePath),
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

class _PhotoEmpty extends StatelessWidget {
  const _PhotoEmpty();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.photo_camera_back_outlined,
            size: 42,
            color: Color(0xFF94A3B8),
          ),
          SizedBox(height: 10),
          Text(
            'No photos attached',
            style: TextStyle(
              color: Color(0xFF102A43),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Capture or upload a photo for this visit.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}
