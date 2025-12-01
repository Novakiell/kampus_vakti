import 'package:cloud_firestore/cloud_firestore.dart'; // Veritabanı
import 'package:firebase_auth/firebase_auth.dart'; // Üyelik
import 'package:flutter/material.dart';
import 'edit_profile_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _isLoading = false;
  bool _isObscure = true;

  // Form elemanları
  final _nameController = TextEditingController();
  final _schoolController = TextEditingController();
  final _departmentController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // --- KAYIT OL FONKSİYONU ---
  Future<void> _register() async {
    // 1. Boş alan kontrolü
    if (_nameController.text.isEmpty ||
        _schoolController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen tüm alanları doldur kanka.")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 2. Firebase AUTH: Kullanıcıyı (Email/Şifre) oluştur
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // 3. FIRESTORE: Kullanıcının detaylarını veritabanına yaz
      // 'users' adında bir klasör açıp, içine kullanıcının ID'si ile dosya açıyoruz.
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'name': _nameController.text.trim(),
        'school': _schoolController.text.trim(),
        'department': _departmentController.text.trim(),
        'email': _emailController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(), // Kayıt tarihi
      });

      if (mounted) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Kayıt Başarılı! Şimdi profilini ayarla."),
      backgroundColor: Colors.green,
    ),
  );
       Navigator.pushReplacement(
    context, 
    MaterialPageRoute(builder: (context) => const EditProfileScreen(isFirstTime: true))
  );
      }

    } on FirebaseAuthException catch (e) {
      String message = "Bir hata oldu";
      if (e.code == 'weak-password') message = "Şifre çok zayıf (En az 6 karakter).";
      if (e.code == 'email-already-in-use') message = "Bu mail zaten kayıtlı.";
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F111A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Aramıza Katıl 🚀",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                "Kampüs profilini oluşturmaya başla.",
                style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.6)),
              ),
              const SizedBox(height: 32),

              _buildNeonInput(controller: _nameController, hint: "Adın Soyadın", icon: Icons.person_outline),
              const SizedBox(height: 16),
              _buildNeonInput(controller: _schoolController, hint: "Üniversiten", icon: Icons.account_balance_outlined),
              const SizedBox(height: 16),
              _buildNeonInput(controller: _departmentController, hint: "Bölümün", icon: Icons.book_outlined),
              const SizedBox(height: 16),
              _buildNeonInput(controller: _emailController, hint: "Okul Mailin", icon: Icons.email_outlined),
              const SizedBox(height: 16),
              _buildNeonInput(
                controller: _passwordController,
                hint: "Şifren",
                icon: Icons.lock_outline,
                isPassword: true,
                isObscure: _isObscure,
                onEyeTap: () => setState(() => _isObscure = !_isObscure),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7F00FF), // Neon Mor
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 10,
                    shadowColor: const Color(0xFF7F00FF).withOpacity(0.5),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("HESAP OLUŞTUR", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
                  icon: Icon(isObscure ? Icons.visibility_off : Icons.visibility, color: Colors.white.withOpacity(0.5)),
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