import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'register_screen.dart'; // Kayıt ekranına gitmek için gerekli
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isObscure = true; // Şifre gizli mi?
  bool _isLoading = false; // Yükleniyor mu?
  
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // --- GİRİŞ YAP FONKSİYONU ---
  Future<void> _login() async {
    // 1. Önce yükleniyor işaretini aç
    setState(() {
      _isLoading = true;
    });

    try {
      // 2. Firebase'e sor: Bu kullanıcı var mı?
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(), // Boşlukları temizle
        password: _passwordController.text.trim(),
      );

      // 3. Başarılıysa burası çalışır
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Giriş Başarılı! Hoşgeldin Kampüslü 🎓"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const HomeScreen()),
  );
        
        // NOT: İleride burada Ana Sayfaya yönlendirme yapacağız.
        // Şimdilik başarılı olduğunu görmek yeterli.
        print("GİRİŞ BAŞARILI, USER ID: ${FirebaseAuth.instance.currentUser?.uid}");
      }

    } on FirebaseAuthException catch (e) {
      // 4. Hata varsa (Şifre yanlış vs.) burası çalışır
      String errorMessage = "Bir hata oluştu";
      
      if (e.code == 'user-not-found') {
        errorMessage = "Bu maile ait kullanıcı bulunamadı.";
      } else if (e.code == 'wrong-password') {
        errorMessage = "Şifre yanlış kanka, tekrar dene.";
      } else if (e.code == 'invalid-email') {
        errorMessage = "Geçersiz mail formatı.";
      } else if (e.code == 'user-disabled') {
        errorMessage = "Bu hesap engellenmiş.";
      } else if (e.code == 'too-many-requests') {
        errorMessage = "Çok fazla deneme yaptın, biraz bekle.";
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      // 5. Her durumda yükleniyor işaretini kapat
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Başlıklar
              const Text(
                "Tekrar Hoşgeldin,",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Kampüs seni bekliyor. Giriş yap ve ortama ak.",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 48),

              // Mail Input
              _buildNeonInput(
                controller: _emailController,
                hint: "Okul Mailin",
                icon: Icons.email_outlined,
              ),
              const SizedBox(height: 20),

              // Şifre Input
              _buildNeonInput(
                controller: _passwordController,
                hint: "Şifren",
                icon: Icons.lock_outline,
                isPassword: true,
                isObscure: _isObscure,
                onEyeTap: () {
                  setState(() {
                    _isObscure = !_isObscure;
                  });
                },
              ),
              
              const SizedBox(height: 12),
              
              // Şifremi Unuttum (Şimdilik boş)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    "Şifremi Unuttum?",
                    style: TextStyle(color: Colors.white.withOpacity(0.5)),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // GİRİŞ BUTONU
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login, // Yükleniyorsa tıklanmaz
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyanAccent,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: Colors.cyanAccent.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 10,
                    shadowColor: Colors.cyanAccent.withOpacity(0.5),
                  ),
                  child: _isLoading 
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3),
                      ) 
                    : const Text(
                        "GİRİŞ YAP",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                ),
              ),

              const SizedBox(height: 24),

              // Kayıt Ol Linki
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Hesabın yok mu? ", style: TextStyle(color: Colors.white.withOpacity(0.6))),
                  GestureDetector(
                    onTap: () {
                      // Kayıt Ekranına Git
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      );
                    },
                    child: const Text(
                      "Hemen Oluştur",
                      style: TextStyle(
                        color: Colors.cyanAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Yardımcı Input Widget'ı
  Widget _buildNeonInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool isObscure = false,
    VoidCallback? onEyeTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? isObscure : false,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
          prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.7)),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    isObscure ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white.withOpacity(0.5),
                  ),
                  onPressed: onEyeTap,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        ),
      ),
    );
  }
}