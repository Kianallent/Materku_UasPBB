import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/material_provider.dart';
import 'screens/login_screen.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize Supabase dengan penanganan error
    await SupabaseService.initialize();
    
    runApp(const MaterkuApp());
  } catch (e) {
    debugPrint('Initialization error: $e');
    // Tetap jalankan app agar tidak langsung force close, 
    // tapi tampilkan pesan error nantinya jika perlu
    runApp(const MaterkuApp());
  }
}

class MaterkuApp extends StatelessWidget {
  const MaterkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MaterialProvider()),
      ],
      child: MaterialApp(
        title: 'Materku',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
            filled: true,
          ),
        ),
        home: const LoginScreen(), 
      ),
    );
  }
}
