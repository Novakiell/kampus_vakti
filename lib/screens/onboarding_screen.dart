import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  Timer? _timer;

  // Işıkların Pozisyonları
  double top1 = 100;
  double left1 = 100;
  double top2 = 300;
  double left2 = 200;

  @override
  void initState() {
    super.initState();
    // Işıkları hareket ettiren zamanlayıcı
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          top1 = Random().nextInt(400).toDouble();
          left1 = Random().nextInt(300).toDouble();
          top2 = Random().nextInt(400) + 200.toDouble();
          left2 = Random().nextInt(300).toDouble();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage == 2) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    
    return Scaffold(
      backgroundColor: const Color(0xFF050505), // Simsiyah Zemin
      body: Stack(
        children: [
          // --- KATMAN 1: HAREKETLİ IŞIKLAR ---
          AnimatedPositioned(
            duration: const Duration(seconds: 3),
            curve: Curves.easeInOut,
            top: top1,
            left: left1,
            child: _buildGlowOrb(const Color(0xFF7F00FF)), // Mor
          ),
          AnimatedPositioned(
            duration: const Duration(seconds: 3),
            curve: Curves.easeInOut,
            top: top2,
            left: left2,
            child: _buildGlowOrb(const Color(0xFF00C6FF)), // Mavi
          ),

          // --- KATMAN 2: NOISE (KUMLANMA) EFEKTİ ---
          // Bu katman o "çizgili" görüntüyü yok eder
          Positioned.fill(
            child: Opacity(
              opacity: 0.07, // Hafif bir doku
              child: Image.network(
                "https://www.transparenttextures.com/patterns/stardust.png",
                repeat: ImageRepeat.repeat,
                fit: BoxFit.cover,
                errorBuilder: (c, o, s) => Container(), // İnternet yoksa boşver
              ),
            ),
          ),

          // --- KATMAN 3: BLUR ---
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 80.0, sigmaY: 80.0),
            child: Container(color: Colors.transparent),
          ),

          // --- KATMAN 4: İÇERİK ---
          PageView(
            controller: _controller,
            onPageChanged: (val) => setState(() => _currentPage = val),
            children: const [
              OnboardingPage(title: "Okey Ekibi", desc: "Dördüncü aranıyor derdine son. Masanı kur.", icon: Icons.casino_outlined),
              OnboardingPage(title: "Study Buddy", desc: "Kütüphanede sabahlayacak partnerini bul.", icon: Icons.school_outlined),
              OnboardingPage(title: "Kampüs Vakti", desc: "Sadece ders değil, eğlence de lazım.", icon: Icons.flash_on_outlined),
            ],
          ),

          // --- KATMAN 5: ALT BUTONLAR ---
          Positioned(
            bottom: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(3, (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(right: 6),
                    height: 6,
                    width: _currentPage == index ? 24 : 6,
                    decoration: BoxDecoration(color: _currentPage == index ? Colors.cyanAccent : Colors.white24, borderRadius: BorderRadius.circular(4)),
                  )),
                ),
                GestureDetector(
                  onTap: _nextPage,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF00C6FF), Color(0xFF0072FF)]),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [BoxShadow(color: const Color(0xFF00C6FF).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 5))],
                    ),
                    child: Text(_currentPage == 2 ? "BAŞLA" : "İLERLE", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Geniş ve yumuşak ışık topu
  Widget _buildGlowOrb(Color color) {
    return Container(
      width: 350,
      height: 350,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(0.6), color.withOpacity(0.0)],
          stops: const [0.0, 0.7],
        ),
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final String title, desc;
  final IconData icon;
  const OnboardingPage({super.key, required this.title, required this.desc, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white12)),
            child: Icon(icon, size: 40, color: Colors.cyanAccent),
          ),
          const SizedBox(height: 32),
          Text(title, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1)),
          const SizedBox(height: 16),
          Text(desc, style: const TextStyle(fontSize: 17, color: Colors.white70, height: 1.5)),
        ],
      ),
    );
  }
}