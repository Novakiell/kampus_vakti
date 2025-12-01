import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Firebase'i başlatmayı dene
    await Firebase.initializeApp();
    print("✅ FIREBASE BAŞARIYLA BAĞLANDI!");
  } catch (e) {
    // Hata varsa konsola yaz
    print("❌ FIREBASE HATASI: $e");
  }
  
  runApp(const KampusVaktiApp());
}

class KampusVaktiApp extends StatelessWidget {
  const KampusVaktiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kampüs Vakti',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        useMaterial3: true,
      ),
      // Eğer Firebase hatası varsa bile uygulamayı aç, Onboarding'i göster
      home: const OnboardingScreen(),
    );
  }
}