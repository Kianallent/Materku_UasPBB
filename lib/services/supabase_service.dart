import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  // TODO: Replace with your actual Supabase URL and Anon Key
  static const String supabaseUrl = 'https://morfxvarvlxjuoeysllm.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1vcmZ4dmFydmx4anVvZXlzbGxtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc4NjgzNzcsImV4cCI6MjA4MzQ0NDM3N30.4ry35EiklWwuZcyl8pC8AMA0QuvcXmEb4m0h2OIwJOg';

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }
}
