import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'home_screen.dart'; 

class EditProfileScreen extends StatefulWidget {
  final bool isFirstTime; 

  const EditProfileScreen({super.key, this.isFirstTime = false});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _departmentController = TextEditingController(); // Sadece bölüm için
  final _bioController = TextEditingController();
  final _ageController = TextEditingController();
  
  bool _isLoading = false;
  int _selectedAvatarIndex = 0;
  
  // Seçilen Üniversiteyi tutacak değişken
  String? _selectedSchool;

  // HAZIR AVATARLAR
  final List<String> _avatars = [
    "👨‍🎓", "👩‍🎓", "👨‍💻", "👩‍💻", "😎", "🤓", "🥳", "👽", "🦊", "hz"
  ];

  // DEV ÜNİVERSİTE LİSTESİ (Alfabetik)
  final List<String> _universities = [
    "Abant İzzet Baysal Üniversitesi",
    "Abdullah Gül Üniversitesi",
    "Acıbadem Üniversitesi",
    "Adnan Menderes Üniversitesi",
    "Afyon Kocatepe Üniversitesi",
    "Akdeniz Üniversitesi",
    "Aksaray Üniversitesi",
    "Alanya Alaaddin Keykubat Üniversitesi",
    "Altınbaş Üniversitesi",
    "Anadolu Üniversitesi",
    "Ankara Hacı Bayram Veli Üniversitesi",
    "Ankara Medipol Üniversitesi",
    "Ankara Üniversitesi",
    "Antalya Bilim Üniversitesi",
    "Artvin Çoruh Üniversitesi",
    "Atatürk Üniversitesi",
    "Atılım Üniversitesi",
    "Bahçeşehir Üniversitesi",
    "Bakırçay Üniversitesi",
    "Balıkesir Üniversitesi",
    "Bandırma Onyedi Eylül Üniversitesi",
    "Bartın Üniversitesi",
    "Başkent Üniversitesi",
    "Batman Üniversitesi",
    "Bayburt Üniversitesi",
    "Beykent Üniversitesi",
    "Beykoz Üniversitesi",
    "Bezmiâlem Vakıf Üniversitesi",
    "Bilecik Şeyh Edebali Üniversitesi",
    "Bingöl Üniversitesi",
    "Biruni Üniversitesi",
    "Bitlis Eren Üniversitesi",
    "Boğaziçi Üniversitesi",
    "Bozok Üniversitesi",
    "Bursa Teknik Üniversitesi",
    "Bursa Uludağ Üniversitesi",
    "Çağ Üniversitesi",
    "Çanakkale Onsekiz Mart Üniversitesi",
    "Çankaya Üniversitesi",
    "Çankırı Karatekin Üniversitesi",
    "Çukurova Üniversitesi",
    "Dicle Üniversitesi",
    "Doğuş Üniversitesi",
    "Dokuz Eylül Üniversitesi",
    "Dumlupınar Üniversitesi",
    "Düzce Üniversitesi",
    "Ege Üniversitesi",
    "Erciyes Üniversitesi",
    "Erzincan Binali Yıldırım Üniversitesi",
    "Erzurum Teknik Üniversitesi",
    "Eskişehir Osmangazi Üniversitesi",
    "Eskişehir Teknik Üniversitesi",
    "Fatih Sultan Mehmet Vakıf Üniversitesi",
    "Fenerbahçe Üniversitesi",
    "Fırat Üniversitesi",
    "Galatasaray Üniversitesi",
    "Gazi Üniversitesi",
    "Gaziantep Üniversitesi",
    "Gebze Teknik Üniversitesi",
    "Gedik Üniversitesi",
    "Giresun Üniversitesi",
    "Gelişim Üniversitesi",
    "Gümüşhane Üniversitesi",
    "Hacettepe Üniversitesi",
    "Hakkari Üniversitesi",
    "Haliç Üniversitesi",
    "Harran Üniversitesi",
    "Hasan Kalyoncu Üniversitesi",
    "Hatay Mustafa Kemal Üniversitesi",
    "Hitit Üniversitesi",
    "Iğdır Üniversitesi",
    "Işık Üniversitesi",
    "İbn Haldun Üniversitesi",
    "İskenderun Teknik Üniversitesi",
    "İstanbul Arel Üniversitesi",
    "İstanbul Aydın Üniversitesi",
    "İstanbul Bilgi Üniversitesi",
    "İstanbul Gelişim Üniversitesi",
    "İstanbul Kent Üniversitesi",
    "İstanbul Kültür Üniversitesi",
    "İstanbul Medeniyet Üniversitesi",
    "İstanbul Medipol Üniversitesi",
    "İstanbul Okan Üniversitesi",
    "İstanbul Sabahattin Zaim Üniversitesi",
    "İstanbul Sağlık ve Teknoloji Üniversitesi",
    "İstanbul Teknik Üniversitesi (İTÜ)",
    "İstanbul Ticaret Üniversitesi",
    "İstanbul Üniversitesi",
    "İstanbul Üniversitesi-Cerrahpaşa",
    "İstanbul Yeni Yüzyıl Üniversitesi",
    "İstinye Üniversitesi",
    "İzmir Bakırçay Üniversitesi",
    "İzmir Demokrasi Üniversitesi",
    "İzmir Ekonomi Üniversitesi",
    "İzmir Kâtip Çelebi Üniversitesi",
    "İzmir Yüksek Teknoloji Enstitüsü",
    "Kadir Has Üniversitesi",
    "Kafkas Üniversitesi",
    "Kahramanmaraş Sütçü İmam Üniversitesi",
    "Karabük Üniversitesi",
    "Karadeniz Teknik Üniversitesi",
    "Karamanoğlu Mehmetbey Üniversitesi",
    "Karatay Üniversitesi",
    "Kastamonu Üniversitesi",
    "Kırıkkale Üniversitesi",
    "Kırklareli Üniversitesi",
    "Kırşehir Ahi Evran Üniversitesi",
    "Kilis 7 Aralık Üniversitesi",
    "Kocaeli Sağlık ve Teknoloji Üniversitesi",
    "Kocaeli Üniversitesi",
    "Koç Üniversitesi",
    "Konya Gıda ve Tarım Üniversitesi",
    "Konya Teknik Üniversitesi",
    "KTO Karatay Üniversitesi",
    "Lokman Hekim Üniversitesi",
    "Maltepe Üniversitesi",
    "Manisa Celal Bayar Üniversitesi",
    "Mardin Artuklu Üniversitesi",
    "Marmara Üniversitesi",
    "MEF Üniversitesi",
    "Mehmet Akif Ersoy Üniversitesi",
    "Mersin Üniversitesi",
    "Mimar Sinan Güzel Sanatlar Üniversitesi",
    "Muğla Sıtkı Koçman Üniversitesi",
    "Munzur Üniversitesi",
    "Muş Alparslan Üniversitesi",
    "Namık Kemal Üniversitesi",
    "Necmettin Erbakan Üniversitesi",
    "Nevşehir Hacı Bektaş Veli Üniversitesi",
    "Niğde Ömer Halisdemir Üniversitesi",
    "Nişantaşı Üniversitesi",
    "Nuh Naci Yazgan Üniversitesi",
    "Ondokuz Mayıs Üniversitesi",
    "Ordu Üniversitesi",
    "Orta Doğu Teknik Üniversitesi (ODTÜ)",
    "Osmaniye Korkut Ata Üniversitesi",
    "Ostim Teknik Üniversitesi",
    "Özyeğin Üniversitesi",
    "Pamukkale Üniversitesi",
    "Piri Reis Üniversitesi",
    "Recep Tayyip Erdoğan Üniversitesi",
    "Sabancı Üniversitesi",
    "Sağlık Bilimleri Üniversitesi",
    "Sakarya Uygulamalı Bilimler Üniversitesi",
    "Sakarya Üniversitesi",
    "Sanko Üniversitesi",
    "Selçuk Üniversitesi",
    "Siirt Üniversitesi",
    "Sinop Üniversitesi",
    "Sivas Cumhuriyet Üniversitesi",
    "Sivas Bilim ve Teknoloji Üniversitesi",
    "Süleyman Demirel Üniversitesi",
    "Şırnak Üniversitesi",
    "TED Üniversitesi",
    "TOBB Ekonomi ve Teknoloji Üniversitesi",
    "Toros Üniversitesi",
    "Trakya Üniversitesi",
    "Türk Hava Kurumu Üniversitesi",
    "Türk-Alman Üniversitesi",
    "Ufuk Üniversitesi",
    "Uşak Üniversitesi",
    "Üsküdar Üniversitesi",
    "Van Yüzüncü Yıl Üniversitesi",
    "Yalova Üniversitesi",
    "Yaşar Üniversitesi",
    "Yeditepe Üniversitesi",
    "Yıldız Teknik Üniversitesi",
    "Yozgat Bozok Üniversitesi",
    "Zonguldak Bülent Ecevit Üniversitesi"
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Verileri Çek
  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        _nameController.text = data['name'] ?? "";
        _departmentController.text = data['department'] ?? ""; // Bölümü ayrı alıyoruz artık
        _bioController.text = data['bio'] ?? "";
        _ageController.text = data['age'] ?? "";
        
        setState(() {
          _selectedAvatarIndex = data['avatarIndex'] ?? 0;
          
          // Eğer veritabanındaki okul listemizde varsa onu seçili yap, yoksa null kalsın
          String? dbSchool = data['school'];
          if (dbSchool != null && _universities.contains(dbSchool)) {
            _selectedSchool = dbSchool;
          }
        });
      }
    }
    setState(() => _isLoading = false);
  }

  // Verileri Kaydet
  Future<void> _saveProfile() async {
    // Kontrol: Okul seçildi mi?
    if (_selectedSchool == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen üniversiteni listeden seç kanka.")),
      );
      return;
    }

    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;
    
    try {
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
        'name': _nameController.text.trim(),
        'school': _selectedSchool, // Seçilen okulu kaydediyoruz
        'department': _departmentController.text.trim(), // Bölümü kaydediyoruz
        'bio': _bioController.text.trim(),
        'age': _ageController.text.trim(),
        'avatarIndex': _selectedAvatarIndex,
        'profileComplete': true,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profilin jilet gibi oldu! ✨"), backgroundColor: Colors.green),
        );
        
        if (widget.isFirstTime) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
        } else {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: $e"), backgroundColor: Colors.red),
      );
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
        title: const Text("Profilini Düzenle", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: widget.isFirstTime 
          ? null 
          : IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // 1. AVATAR SEÇİMİ
                const Text("Avatarını Seç", style: TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _avatars.length,
                    itemBuilder: (context, index) {
                      final isSelected = _selectedAvatarIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedAvatarIndex = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.cyanAccent.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.cyanAccent : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: Text(
                            _avatars[index],
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 32),

                // 2. INPUTLAR
                _buildNeonInput(controller: _nameController, hint: "Adın Soyadın", icon: Icons.person),
                const SizedBox(height: 16),
                _buildNeonInput(controller: _ageController, hint: "Yaşın", icon: Icons.cake, isNumber: true),
                
                const SizedBox(height: 16),
                
                // --- YENİ ÜNİVERSİTE SEÇİM KUTUSU (DROPDOWN) ---
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSchool,
                      hint: Text("Üniversiteni Seç", style: TextStyle(color: Colors.white.withOpacity(0.4))),
                      dropdownColor: const Color(0xFF1A1D26), // Menü rengi koyu olsun
                      icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      items: _universities.map((String school) {
                        return DropdownMenuItem<String>(
                          value: school,
                          child: Text(school),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedSchool = newValue;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                _buildNeonInput(controller: _departmentController, hint: "Bölümün (Örn: Bilgisayar Müh.)", icon: Icons.school_outlined),
                const SizedBox(height: 16),
                _buildNeonInput(controller: _bioController, hint: "Kısa Biyografi (Ortamlarda satarsın)", icon: Icons.edit, maxLines: 3),

                const SizedBox(height: 40),

                // 3. KAYDET BUTONU
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7F00FF), // Neon Mor
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 10,
                      shadowColor: const Color(0xFF7F00FF).withOpacity(0.5),
                    ),
                    child: Text(
                      widget.isFirstTime ? "BAŞLAYALIM 🚀" : "KAYDET", 
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildNeonInput({
    required TextEditingController controller, 
    required String hint, 
    required IconData icon, 
    int maxLines = 1,
    bool isNumber = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.white54),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        ),
      ),
    );
  }
}