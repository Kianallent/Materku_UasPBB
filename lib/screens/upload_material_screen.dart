import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/material_provider.dart';
import '../utils/image_helper.dart';

class UploadMaterialScreen extends StatefulWidget {
  const UploadMaterialScreen({super.key});

  @override
  State<UploadMaterialScreen> createState() => _UploadMaterialScreenState();
}

class _UploadMaterialScreenState extends State<UploadMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _subjectController = TextEditingController();
  String _fileType = 'pdf';
  File? _selectedFile;

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png', 'pptx'],
    );

    if (result != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        String ext = result.files.single.extension?.toLowerCase() ?? '';
        if (ext == 'pdf') _fileType = 'pdf';
        else if (ext == 'pptx') _fileType = 'presentation';
        else _fileType = 'image';
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final file = await ImageHelper.pickImage(source);
    if (file != null) {
      setState(() {
        _selectedFile = file;
        _fileType = 'image';
      });
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.file_present),
                title: const Text('Pilih Dokumen (PDF, PPTX)'),
                onTap: () {
                  Navigator.pop(context);
                  _pickFile();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Ambil dari Galeri Foto'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate() || _selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi data dan pilih file')),
      );
      return;
    }

    final success = await context.read<MaterialProvider>().uploadMaterial(
      title: _titleController.text,
      description: _descController.text,
      subject: _subjectController.text,
      fileType: _fileType,
      file: _selectedFile!,
    );

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berhasil mengunggah materi!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<MaterialProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Unggah Materi Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Judul Materi'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(labelText: 'Mata Pelajaran/Kuliah'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Deskripsi Singkat'),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              
              // --- AREA PREVIEW FILE / GAMBAR ---
              if (_selectedFile != null && _fileType == 'image')
                Container(
                  height: 200,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(image: FileImage(_selectedFile!), fit: BoxFit.cover),
                  ),
                ),

              OutlinedButton.icon(
                onPressed: _showPickerOptions,
                icon: const Icon(Icons.add_a_photo),
                label: Text(_selectedFile == null 
                  ? 'Pilih Materi (File/Kamera/Galeri)' 
                  : 'Terpilih: ${_selectedFile!.path.split('/').last}'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Simpan & Publikasikan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
