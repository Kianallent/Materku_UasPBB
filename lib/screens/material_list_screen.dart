import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/material_provider.dart';
import '../models/learning_material.dart';
import 'upload_material_screen.dart';
import 'subject_materials_screen.dart';
import 'material_detail_screen.dart';

class MaterialListScreen extends StatefulWidget {
  const MaterialListScreen({super.key});

  @override
  State<MaterialListScreen> createState() => _MaterialListScreenState();
}

class _MaterialListScreenState extends State<MaterialListScreen> {
  int _currentIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MaterialProvider>().fetchMaterials();
    });
  }

  void _onSearchChanged(String val) {
    setState(() => _isSearching = val.isNotEmpty);
    if (val.isEmpty) {
      context.read<MaterialProvider>().fetchMaterials();
    } else {
      context.read<MaterialProvider>().search(val);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MaterialProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _searchController.clear();
              _onSearchChanged('');
              provider.fetchMaterials();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Bar Pencarian (Hanya muncul di tab Dashboard/Populer)
          if (_currentIndex != 2)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Cari materi...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _isSearching ? IconButton(icon: const Icon(Icons.clear), onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  }) : null,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          Expanded(
            child: _buildCurrentTab(provider),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Populer'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Favorit'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const UploadMaterialScreen()),
        ),
        label: const Text('Materi Baru'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  String _getTitle() {
    switch (_currentIndex) {
      case 0: return 'Materku - Koleksi';
      case 1: return 'Materi Terpopuler';
      case 2: return 'Favorit Saya';
      default: return 'Materku';
    }
  }

  Widget _buildCurrentTab(MaterialProvider provider) {
    if (provider.isLoading && provider.materials.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.materials.isEmpty && _currentIndex != 0) {
      return const Center(child: Text('Belum ada data.'));
    }

    switch (_currentIndex) {
      case 0: // DASHBOARD (Folder atau Hasil Pencarian)
        return _isSearching 
            ? _buildMaterialList(provider.materials) 
            : _buildFolderGrid(provider);
      case 1: // POPULER
        return _buildMaterialList(provider.popularMaterials);
      case 2: // FAVORIT
        final favs = provider.favoriteMaterials;
        return favs.isEmpty 
            ? const Center(child: Text('Belum ada materi favorit.')) 
            : _buildMaterialList(favs);
      default:
        return const SizedBox();
    }
  }

  // TAMPILAN FOLDER (Dashboard Utama)
  Widget _buildFolderGrid(MaterialProvider provider) {
    final grouped = <String, int>{};
    for (var m in provider.materials) {
      grouped[m.subject] = (grouped[m.subject] ?? 0) + 1;
    }
    final subjects = grouped.keys.toList();

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        return InkWell(
          onTap: () {
            final list = provider.materials.where((m) => m.subject == subject).toList();
            Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectMaterialsScreen(subject: subject, materials: list)));
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.folder, size: 48, color: Colors.blue),
                const SizedBox(height: 8),
                Text(subject, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                Text('${grouped[subject]} Materi', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        );
      },
    );
  }

  // TAMPILAN LIST MATERI (Untuk Populer, Favorit, dan Pencarian)
  Widget _buildMaterialList(List<LearningMaterial> list) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final m = list[index];
        return ListTile(
          leading: _buildFileIcon(m.fileType),
          title: Text(m.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${m.subject} • ${m.downloadCount} views'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MaterialDetailScreen(material: m))),
        );
      },
    );
  }

  Widget _buildFileIcon(String type) {
    IconData icon;
    Color color;
    switch (type.toLowerCase()) {
      case 'pdf': icon = Icons.picture_as_pdf; color = Colors.red; break;
      case 'image': icon = Icons.image; color = Colors.green; break;
      case 'presentation': icon = Icons.slideshow; color = Colors.orange; break;
      default: icon = Icons.insert_drive_file; color = Colors.blue;
    }
    return CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color, size: 20));
  }
}
