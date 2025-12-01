import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart'; // Mail için gerekli

class PostDetailScreen extends StatelessWidget {
  final QueryDocumentSnapshot post; // Tıklanan ilanın verisi

  const PostDetailScreen({super.key, required this.post});

  // --- İLANI SİLME FONKSİYONU ---
  Future<void> _deletePost(BuildContext context) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D26),
        title: const Text("İlanı Sil?", style: TextStyle(color: Colors.white)),
        content: const Text("Bu işlem geri alınamaz kanka. Sileyim mi?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Vazgeç", style: TextStyle(color: Colors.grey))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("SİL", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance.collection('posts').doc(post.id).delete();
        if (context.mounted) {
          Navigator.pop(context); // Sayfayı kapat
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("İlan silindi."), backgroundColor: Colors.red));
        }
      } catch (e) {
        print("Silme hatası: $e");
      }
    }
  }

  // --- İLETİŞİM FONKSİYONU (MAİL AÇAR) ---
  Future<void> _contactUser(BuildContext context) async {
    // İlan sahibinin bilgilerini alalım
    String ownerName = post['authorName'];
    String postTitle = post['title'];
    
    // NOT: Gerçek uygulamada burası post['email'] olmalı. 
    // Şimdilik test için statik bir mail yazıyoruz veya senin mailini koyabilirsin.
    String email = "ornek.ogrenci@kampus.edu.tr"; 

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=Kampüs Vakti: $postTitle Hakkında&body=Selam $ownerName, ilanını gördüm...',
    );

    try {
      // Mail uygulamasını açmayı dene
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Telefonunda Mail uygulaması bulunamadı.")),
          );
        }
      }
    } catch (e) {
      print("Mail hatası: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    // İlan benim mi?
    final bool isMyPost = currentUser != null && currentUser.uid == post['authorId'];
    
    // Zaman Formatı
    String timeAgo = "Az önce";
    try { timeAgo = timeago.format(post['createdAt'].toDate(), locale: 'tr'); } catch (e) {}

    // Kategori Rengi
    Color accentColor = Colors.cyanAccent;
    if (post['category'] == "Okey") accentColor = Colors.redAccent;
    if (post['category'] == "Yemek & Kafe") accentColor = Colors.orangeAccent;
    if (post['category'] == "Ders") accentColor = Colors.greenAccent;
    if (post['category'] == "Spor") accentColor = Colors.purpleAccent;

    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F111A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // EĞER İLAN BENİMSE SİL BUTONU
          if (isMyPost)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => _deletePost(context),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kategori Etiketi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accentColor.withOpacity(0.3)),
              ),
              child: Text(post['category'], style: TextStyle(color: accentColor, fontWeight: FontWeight.bold)),
            ),
            
            const SizedBox(height: 24),

            // Başlık
            Text(
              post['title'],
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2),
            ),

            const SizedBox(height: 16),

            // Yazar Bilgisi
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white10,
                  child: Text(post['authorName'][0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post['authorName'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(timeAgo, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 32),
            Divider(color: Colors.white.withOpacity(0.1)),
            const SizedBox(height: 32),

            // Açıklama
            const Text(
              "DETAYLAR",
              style: TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 2),
            ),
            const SizedBox(height: 12),
            Text(
              post['description'],
              style: TextStyle(fontSize: 18, color: Colors.white.withOpacity(0.9), height: 1.6),
            ),

            const SizedBox(height: 50),

            // İLETİŞİM BUTONU (Başkasıysa Görünür)
            if (!isMyPost)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () => _contactUser(context),
                  icon: const Icon(Icons.mail_outline),
                  label: const Text("İLETİŞİME GEÇ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}