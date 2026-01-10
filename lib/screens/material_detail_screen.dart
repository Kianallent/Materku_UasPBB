import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../models/learning_material.dart';
import '../providers/material_provider.dart';
import 'package:intl/intl.dart';

class MaterialDetailScreen extends StatelessWidget {
  final LearningMaterial material;

  const MaterialDetailScreen({super.key, required this.material});

  Future<void> _handleViewMaterial(BuildContext context) async {
    final provider = context.read<MaterialProvider>();
    await provider.markAsDownloaded(material.id); // Tambah jumlah download

    final Uri url = Uri.parse(material.fileUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka file')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Materi'),
        actions: [
          Consumer<MaterialProvider>(
            builder: (context, provider, child) {
              final isFav = provider.isFavorite(material.id);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.bookmark : Icons.bookmark_border,
                  color: isFav ? Colors.blue : null,
                ),
                onPressed: () => provider.toggleFavorite(material.id),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => Share.share(
                'Lihat materi "${material.title}" di Materku!\nLink: ${material.fileUrl}'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildMaterialPreview(),
            ),
            const SizedBox(height: 24),
            Text(
              material.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(material.subject, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ),
                const Spacer(),
                const Icon(Icons.download_rounded, size: 18, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${material.downloadCount} kali dilihat', style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const Divider(height: 40),
            Text('Deskripsi', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(material.description.isEmpty ? 'Tidak ada deskripsi.' : material.description, style: const TextStyle(fontSize: 16, height: 1.5)),
            const SizedBox(height: 32),
            Center(
              child: Column(
                children: [
                  const Text('Scan QR untuk Berbagi:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 12),
                  QrImageView(data: material.fileUrl, version: QrVersions.auto, size: 140.0),
                ],
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () => _handleViewMaterial(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.remove_red_eye),
                label: const Text('BACA / LIHAT MATERI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialPreview() {
    if (material.fileType == 'image') {
      return CachedNetworkImage(
        imageUrl: material.fileUrl,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 50),
      );
    }
    return Container(
      height: 150,
      width: double.infinity,
      color: Colors.blue[50],
      child: Icon(
        material.fileType == 'pdf' ? Icons.picture_as_pdf : Icons.insert_drive_file,
        size: 80,
        color: material.fileType == 'pdf' ? Colors.red : Colors.blue,
      ),
    );
  }
}
