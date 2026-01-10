import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/learning_material.dart';
import 'supabase_service.dart';

class MaterialApi {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<LearningMaterial>> getMaterials() async {
    try {
      final response = await _client
          .from('materials')
          .select()
          .order('created_at', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      return data.map((json) => LearningMaterial.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<LearningMaterial>> searchMaterials(String query) async {
    try {
      final response = await _client
          .from('materials')
          .select()
          .or('title.ilike.%$query%,subject.ilike.%$query%,description.ilike.%$query%')
          .order('created_at', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      return data.map((json) => LearningMaterial.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> incrementDownloadCount(String materialId) async {
    try {
      // In a real app, you might use an RPC function to increment atomically
      // For simplicity, we'll skip the atomic increment here or assume it's handled via RPC
    } catch (e) {
      print('Error incrementing download: $e');
    }
  }
}
