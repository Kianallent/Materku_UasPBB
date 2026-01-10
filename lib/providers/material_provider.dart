import 'dart:io';
import 'package:flutter/material.dart';
import '../models/learning_material.dart';
import '../services/material_api.dart';
import '../services/supabase_service.dart';

class MaterialProvider with ChangeNotifier {
  final MaterialApi _api = MaterialApi();
  
  List<LearningMaterial> _materials = [];
  List<LearningMaterial> get materials => _materials;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Set untuk menyimpan ID favorit (Daftar Pribadi)
  final Set<String> _favoriteIds = {};

  Future<void> fetchMaterials() async {
    _isLoading = true;
    notifyListeners();
    try {
      _materials = await _api.getMaterials();
    } catch (e) {
      debugPrint("Error fetching materials: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fitur Popularitas: Mengambil 5 materi dengan download terbanyak
  List<LearningMaterial> get popularMaterials {
    List<LearningMaterial> sorted = List.from(_materials);
    sorted.sort((a, b) => b.downloadCount.compareTo(a.downloadCount));
    return sorted.take(5).toList();
  }

  // Fitur Favorite: Mendapatkan daftar materi yang ditandai sebagai favorit
  List<LearningMaterial> get favoriteMaterials =>
      _materials.where((m) => _favoriteIds.contains(m.id)).toList();

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  // Fungsi untuk menambah jumlah download ke database
  Future<void> markAsDownloaded(String id) async {
    try {
      await SupabaseService.client.rpc('increment_download', params: {'row_id': id});
      // Update local data agar UI langsung berubah
      final index = _materials.indexWhere((m) => m.id == id);
      if (index != -1) {
        final m = _materials[index];
        _materials[index] = LearningMaterial(
          id: m.id,
          title: m.title,
          description: m.description,
          subject: m.subject,
          fileUrl: m.fileUrl,
          fileType: m.fileType,
          downloadCount: m.downloadCount + 1,
          createdAt: m.createdAt,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error incrementing download: $e");
    }
  }

  Future<void> search(String query) async {
    _isLoading = true;
    notifyListeners();
    try {
      _materials = await _api.searchMaterials(query);
    } catch (e) {
      debugPrint("Error searching: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> uploadMaterial({
    required String title,
    required String description,
    required String subject,
    required String fileType,
    required File file,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
      final path = 'uploads/$fileName';
      
      await SupabaseService.client.storage.from('materials').upload(path, file);
      final fileUrl = SupabaseService.client.storage.from('materials').getPublicUrl(path);

      final response = await SupabaseService.client.from('materials').insert({
        'title': title,
        'description': description,
        'subject': subject,
        'file_type': fileType,
        'file_url': fileUrl,
      }).select().single();

      final newMaterial = LearningMaterial.fromJson(response);
      _materials.insert(0, newMaterial);
      return true;
    } catch (e) {
      debugPrint("Upload error: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
