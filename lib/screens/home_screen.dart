import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'add_post_screen.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'post_detail_screen.dart'; // Detay sayfası importu

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = "Tümü";
  String? _userSchool;
  String? _userName;
  String _userAvatar = "😎";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('tr', timeago.TrMessages());
    _getUserInfo();
  }

  Future<void> _getUserInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists && mounted) {
        setState(() {
          _userSchool = doc.data()?['school'];
          _userName = doc.data()?['name'];
          _userAvatar = doc.data()?['avatar'] ?? "😎";
          _isLoading = false;
        });
      }
    }
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(backgroundColor: Color(0xFF0F111A), body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      body: Stack(
        children: [
          // 1. ARKA PLAN IŞIKLARI
          Positioned(top: -100, left: -50, child: _buildGlow(Colors.purpleAccent)),
          Positioned(bottom: 100, right: -50, child: _buildGlow(Colors.cyanAccent)),

          // 2. NOISE KATMANI (Kalite artıran doku)
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: Image.network(
                "https://www.transparenttextures.com/patterns/stardust.png",
                repeat: ImageRepeat.repeat,
                fit: BoxFit.cover,
                errorBuilder: (c, o, s) => Container(),
              ),
            ),
          ),

          // 3. İÇERİK
          SafeArea(
            child: Column(
              children: [
                // ÜST BAR
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Selam, $_userName 👋", style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16)),
                          SizedBox(
                            width: 250,
                            child: Text(_userSchool ?? "Okul Seçilmedi", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ),
                      // PROFİL EMOJİSİ
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen(isFirstTime: false))).then((_) => _getUserInfo()),
                        child: Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.1),
                            border: Border.all(color: Colors.cyanAccent.withOpacity(0.5), width: 1.5),
                          ),
                          child: Center(child: Text(_userAvatar, style: const TextStyle(fontSize: 28))),
                        ),
                      ),
                    ],
                  ),
                ),

                // KATEGORİLER
                SizedBox(
                  height: 50,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 20),
                    children: [
                      _buildChip("Tümü", Icons.all_inclusive),
                      _buildChip("Yemek & Kafe", Icons.fastfood),
                      _buildChip("Okey", Icons.casino),
                      _buildChip("Ders", Icons.book),
                      _buildChip("Etkinlik", Icons.music_note),
                      _buildChip("Spor", Icons.sports_soccer),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // İLANLAR LİSTESİ
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _getPostStream(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.cyan));
                      
                      if (_userSchool == null) return Center(child: TextButton(onPressed: (){Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));}, child: const Text("İlanları görmek için OKULUNU SEÇ 👆", style: TextStyle(color: Colors.orangeAccent))));

                      if (snapshot.data!.docs.isEmpty) return Center(child: Text("Henüz ilan yok.", style: TextStyle(color: Colors.white54)));

                      return ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: snapshot.data!.docs.length,
                        itemBuilder: (context, index) {
                          var post = snapshot.data!.docs[index];
                          return _buildGlassCard(post, context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      
      // EKLEME BUTONU
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if(_userSchool == null) {
             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Önce okulunu seç kanka!")));
             return;
          }
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddPostScreen()));
        },
        backgroundColor: const Color(0xFF7F00FF),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }

  // --- ARKA PLAN IŞIK EFEKTİ ---
  Widget _buildGlow(Color color) {
    return Container(
      width: 300, height: 300,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color.withOpacity(0.4), color.withOpacity(0.0)], stops: const [0.0, 0.6]),
      ),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100), child: Container(color: Colors.transparent)),
    );
  }

  // --- CAM GÖRÜNÜMLÜ KART ---
  Widget _buildGlassCard(QueryDocumentSnapshot post, BuildContext context) {
    String timeAgo = "Az önce";
    try { timeAgo = timeago.format(post['createdAt'].toDate(), locale: 'en_short'); } catch (e) {}
    
    Color accentColor = Colors.cyanAccent;
    if (post['category'] == "Okey") accentColor = Colors.redAccent;
    if (post['category'] == "Yemek & Kafe") accentColor = Colors.orangeAccent;
    if (post['category'] == "Ders") accentColor = Colors.greenAccent;
    if (post['category'] == "Spor") accentColor = Colors.purpleAccent;

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PostDetailScreen(post: post))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.03)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: accentColor.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                    child: Text(post['category'], style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  Text(timeAgo, style: TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 12),
              Text(post['title'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(post['description'], style: TextStyle(color: Colors.white70, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 15),
              Row(
                children: [
                  CircleAvatar(radius: 12, backgroundColor: Colors.white10, child: Text(post['authorName'][0], style: const TextStyle(fontSize: 10, color: Colors.white))),
                  const SizedBox(width: 8),
                  Text(post['authorName'], style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Stream<QuerySnapshot> _getPostStream() {
    final col = FirebaseFirestore.instance.collection('posts');
    if (_userSchool == null) return col.limit(0).snapshots();
    if (_selectedCategory == "Tümü") return col.where('school', isEqualTo: _userSchool).orderBy('createdAt', descending: true).snapshots();
    return col.where('school', isEqualTo: _userSchool).where('category', isEqualTo: _selectedCategory).orderBy('createdAt', descending: true).snapshots();
  }

  Widget _buildChip(String label, IconData icon) {
    bool selected = _selectedCategory == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.cyanAccent : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Colors.cyanAccent : Colors.white.withOpacity(0.1)),
        ),
        child: Row(children: [Icon(icon, size: 18, color: selected ? Colors.black : Colors.white), const SizedBox(width: 5), Text(label, style: TextStyle(color: selected ? Colors.black : Colors.white, fontWeight: FontWeight.bold))]),
      ),
    );
  }
}