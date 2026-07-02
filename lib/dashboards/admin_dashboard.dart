import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/login_page.dart';
import '../screens/students/kelola_siswa_page.dart';
import '../screens/teachers/admin_kelola_guru_page.dart';
import '../screens/announcements/admin_kelola_pengumuman_page.dart';
import '../screens/schedules/admin_kelola_jadwal_page.dart';
import '../widgets/modern_dashboard_header.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Future<int> countStudents() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("students")
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  Future<int> countTeachers() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("users")
        .where("role", isEqualTo: "guru")
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  Future<int> countAnnouncements() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("announcements")
        .count()
        .get();
    return snapshot.count ?? 0;
  }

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
    // 🌑 Dark Mode Check
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    Color cardColor = isDark ? Colors.grey[850]! : Colors.white;
    Color headingColor = isDark ? Colors.white : const Color(0xFF1A237E);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          const ModernDashboardHeader(
            title: "Admin Portal",
            subtitle: "Panel Kendali Utama",
            roleIcon: Icons.admin_panel_settings,
          ),
          Expanded(
            child: FutureBuilder<List<int>>(
              future: Future.wait([
                countStudents(),
                countTeachers(),
                countAnnouncements(),
              ]),
              builder: (context, snapshot) {
                final totalSiswa = snapshot.data?[0] ?? 0;
                final totalGuru = snapshot.data?[1] ?? 0;
                final totalInfo = snapshot.data?[2] ?? 0;
                const totalKelas = 9;

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      "Overview Data",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: headingColor,
                      ),
                    ),
                    const SizedBox(height: 15),

                    // --- METRICS ROW ---
                    SizedBox(
                      height: 135,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildStatCard(
                            "Total Siswa",
                            "$totalSiswa",
                            Icons.people,
                            Colors.blue,
                            cardColor,
                          ),
                          const SizedBox(width: 12),
                          _buildStatCard(
                            "Total Guru",
                            "$totalGuru",
                            Icons.school,
                            Colors.green,
                            cardColor,
                          ),
                          const SizedBox(width: 12),
                          _buildStatCard(
                            "Total Kelas",
                            "$totalKelas",
                            Icons.class_,
                            Colors.orange,
                            cardColor,
                          ),
                          const SizedBox(width: 12),
                          _buildStatCard(
                            "Pengumuman",
                            "$totalInfo",
                            Icons.campaign,
                            Colors.red,
                            cardColor,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),
                    Text(
                      "Manajemen Sistem",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: headingColor,
                      ),
                    ),
                    const SizedBox(height: 15),

                    // --- MENU GRID ---
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: 1.1,
                      children: [
                        _buildMenuCard(
                          context,
                          "Kelola Siswa",
                          Icons.people_alt,
                          Colors.indigo,
                          cardColor,
                          isDark,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const KelolaSiswaPage(),
                            ),
                          ),
                        ),

                        _buildMenuCard(
                          context,
                          "Kelola Guru",
                          Icons.person_outline,
                          Colors.teal,
                          cardColor,
                          isDark,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AdminKelolaGuruPage(),
                            ),
                          ),
                        ),

                        _buildMenuCard(
                          context,
                          "Kelola Jadwal",
                          Icons.calendar_month,
                          Colors.brown,
                          cardColor,
                          isDark,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AdminKelolaJadwalPage(),
                            ),
                          ),
                        ),

                        _buildMenuCard(
                          context,
                          "Kelola Info",
                          Icons.notifications_active,
                          Colors.deepOrange,
                          cardColor,
                          isDark,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AdminKelolaPengumumanPage(),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // --- LOGOUT BUTTON ---
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => logout(context),
                        icon: const Icon(Icons.logout),
                        label: const Text("Logout System"),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          foregroundColor: Colors.red,
                          side: BorderSide(color: Colors.red.shade200),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: cardColor, // Adapts to Dark Mode
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    Color bgColor,
  ) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 28),
              const Spacer(),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Color bgColor,
    bool isDark,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: isDark
              ? null
              : Border.all(
                  color: Colors.grey.shade100,
                ), // Remove border in dark mode
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isDark ? Colors.white70 : Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
