import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/photo.dart';
import '../services/services.dart';

/// Halaman form untuk menambah foto baru ([photo] == null)
/// atau mengedit judul, deskripsi, dan mengganti foto ([photo] != null).
class FormPhotoPage extends StatefulWidget {
  final Photo? photo;

  const FormPhotoPage({
    super.key,
    this.photo,
  });

  @override
  State<FormPhotoPage> createState() => _FormPhotoPageState();
}

class _FormPhotoPageState extends State<FormPhotoPage> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  XFile? _selectedImage;
  Uint8List? _selectedBytes;
  bool _isSaving = false;

  bool get _isEditMode => widget.photo != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.photo?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.photo?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      setState(() {
        _selectedImage = picked;
        _selectedBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto: $e')),
      );
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_isEditMode && _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih foto terlebih dahulu.')),
      );
      return;
    }

    final title = _titleController.text.trim();
    final rawDescription = _descriptionController.text.trim();
    final description = rawDescription.isEmpty ? null : rawDescription;

    setState(() => _isSaving = true);

    try {
      if (_isEditMode) {
        await photoService.updatePhoto(
          photo: widget.photo!,
          title: title,
          description: description,
          newImage: _selectedImage,
        );
      } else {
        await photoService.createPhoto(
          title: title,
          description: description,
          image: _selectedImage!,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Foto berhasil diperbarui'
                : 'Foto berhasil ditambahkan',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildPreview() {
    Widget content;

    if (_selectedBytes != null) {
      content = Image.memory(
        _selectedBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 240,
      );
    } else if (_isEditMode) {
      content = Image.network(
        widget.photo!.imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 240,
        errorBuilder: (_, _, _) => const SizedBox(
          height: 240,
          child: Center(child: Icon(Icons.broken_image, size: 48)),
        ),
      );
    } else {
      content = SizedBox(
        height: 240,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 8),
            const Text('Belum ada foto dipilih'),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: content,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Foto' : 'Tambah Foto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildPreview(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isSaving
                        ? null
                        : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(_isEditMode ? 'Ganti dari Galeri' : 'Galeri'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isSaving
                        ? null
                        : () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(_isEditMode ? 'Ganti via Kamera' : 'Kamera'),
                  ),
                ),
              ],
            ),
            if (_isEditMode && _selectedImage != null) ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _isSaving
                      ? null
                      : () => setState(() {
                            _selectedImage = null;
                            _selectedBytes = null;
                          }),
                  icon: const Icon(Icons.undo, size: 18),
                  label: const Text('Batal ganti foto'),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              enabled: !_isSaving,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Judul foto',
                hintText: 'Masukkan judul foto',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              enabled: !_isSaving,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi (opsional)',
                hintText: 'Tambahkan keterangan foto...',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _isSaving
                    ? 'Menyimpan...'
                    : (_isEditMode ? 'Simpan Perubahan' : 'Simpan Foto'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
