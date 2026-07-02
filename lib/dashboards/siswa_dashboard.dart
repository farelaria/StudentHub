import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/login_page.dart';
import '../screens/students/siswa_biodata_page.dart';
import '../screens/announcements/siswa_pengumuman_page.dart';
import '../screens/schedules/siswa_jadwal_page.dart';
import '../screens/grades/siswa_rapor_page.dart';
import '../screens/grades/siswa_grafik_nilai_page.dart';
import '../widgets/modern_dashboard_header.dart';

class SiswaDashboard extends StatelessWidget {
  const SiswaDashboard({super.key});

  void logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    // 🌑 Dark Mode Variables
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    Color cardColor = isDark ? Colors.grey[850]! : Colors.white;
    Color headingColor = isDark ? Colors.white : const Color(0xFF1A237E);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("students")
            .doc(uid)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData)
            return const Center(child: CircularProgressIndicator());

          var data = snap.data!;
          if (!data.exists) {
            return Center(
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SiswaBiodataPage()),
                ),
                child: const Text("Lengkapi Biodata"),
              ),
            );
          }

          String nama = data["nama"] ?? "Siswa";
          String kelas = "${data['kelas'] ?? ''} ${data['jurusan'] ?? ''}";
          String? foto = data["photoUrl"];

          return SingleChildScrollView(
            child: Column(
              children: [
                ModernDashboardHeader(
                  title: "Halo, $nama",
                  subtitle: "Siswa • Kelas $kelas",
                  profileUrl: foto,
                  roleIcon: Icons.school,
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Akses Cepat",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: headingColor,
                        ),
                      ),
                      const SizedBox(height: 15),

                      Row(
                        children: [
                          Expanded(
                            child: _buildModernCard(
                              context,
                              "Jadwal",
                              Icons.calendar_month,
                              Colors.blue,
                              cardColor,
                              isDark,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SiswaJadwalPage(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildModernCard(
                              context,
                              "Pengumuman",
                              Icons.campaign,
                              Colors.orange,
                              cardColor,
                              isDark,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SiswaPengumumanPage(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: _buildModernCard(
                              context,
                              "Rapor",
                              Icons.grade,
                              Colors.green,
                              cardColor,
                              isDark,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SiswaRaporPage(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildModernCard(
                              context,
                              "Biodata",
                              Icons.person,
                              Colors.purple,
                              cardColor,
                              isDark,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SiswaBiodataPage(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // GRAFIK CARD
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SiswaGrafikNilaiPage(),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF673AB7), Color(0xFF9575CD)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.purple.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.bar_chart,
                                color: Colors.white,
                                size: 40,
                              ),
                              SizedBox(width: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Analisis Nilai",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "Lihat grafik perkembanganmu",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              Spacer(),
                              Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white70,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      Text(
                        "Informasi Terbaru",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: headingColor,
                        ),
                      ),
                      const SizedBox(height: 10),

                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection("announcements")
                            .orderBy("timestamp", descending: true)
                            .limit(1)
                            .snapshots(),
                        builder: (context, snapA) {
                          if (!snapA.hasData || snapA.data!.docs.isEmpty) {
                            return Card(
                              color: cardColor,
                              child: const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text("Belum ada pengumuman"),
                              ),
                            );
                          }
                          var a = snapA.data!.docs.first;
                          return Container(
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.notifications_active,
                                  color: Colors.red,
                                ),
                              ),
                              title: Text(
                                a["title"],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                a["content"],
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.grey),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: Colors.grey,
                              ),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SiswaPengumumanPage(),
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => logout(context),
                          icon: const Icon(Icons.logout),
                          label: const Text("Logout"),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: Colors.red.shade200),
                            foregroundColor: Colors.red,
                            backgroundColor: cardColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 🔥 FIXED WIDGET with Dark Mode Support
  Widget _buildModernCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Color bgColor,
    bool isDark,
    VoidCallback onTap,
  ) {
    return Material(
      color: bgColor, // Adapts to Dark Mode
      elevation: 2,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: color.withOpacity(0.1),
        highlightColor: color.withOpacity(0.05),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: isDark ? Colors.white70 : Colors.grey.shade800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
