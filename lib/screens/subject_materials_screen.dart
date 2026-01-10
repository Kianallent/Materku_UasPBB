import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/learning_material.dart';
import 'material_detail_screen.dart';

class SubjectMaterialsScreen extends StatelessWidget {
  final String subject;
  final List<LearningMaterial> materials;

  const SubjectMaterialsScreen({
    super.key,
    required this.subject,
    required this.materials,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Materi: $subject'),
      ),
      body: materials.isEmpty
          ? const Center(child: Text('Belum ada materi untuk mata kuliah ini.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: materials.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final material = materials[index];
                return ListTile(
                  leading: _buildThumbnail(material),
                  title: Text(material.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(material.fileType.toUpperCase()),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => MaterialDetailScreen(material: material)),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildThumbnail(LearningMaterial material) {
    if (material.fileType.toLowerCase() == 'image') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: CachedNetworkImage(
          imageUrl: material.fileUrl,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(color: Colors.grey[200]),
          errorWidget: (context, url, error) => const Icon(Icons.image),
        ),
      );
    }
    
    IconData icon;
    Color color;
    switch (material.fileType.toLowerCase()) {
      case 'pdf': icon = Icons.picture_as_pdf; color = Colors.red; break;
      case 'presentation': icon = Icons.slideshow; color = Colors.orange; break;
      default: icon = Icons.insert_drive_file; color = Colors.blue;
    }
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(icon, color: color),
    );
  }
}
