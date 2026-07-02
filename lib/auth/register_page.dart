import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final tokenController = TextEditingController();

  String selectedRole = "siswa";
  String? selectedGuruBundle;
  bool isLoading = false;

  final String adminToken = "ADMIN123";
  final String guruToken = "GURU123";

  // Teacher Bundles
  final List<String> teacherBundles = [
    "MIPA (Matematika, Fisika, Kimia, Biologi)",
    "IPS (Sejarah, Sosiologi, Geografi, Ekonomi)",
    "Bahasa (Indo, Inggris, Sastra, Antropologi)",
    "Umum A (Agama, PKn, PJOK)",
    "Umum B (Seni, PKWU, Informatika)",
  ];

  Future<void> register() async {
    setState(() => isLoading = true);

    // 1. Validate Secret Code
    if (selectedRole == "admin" && tokenController.text != adminToken) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Kode Akses Admin Salah!")));
      setState(() => isLoading = false);
      return;
    }

    if (selectedRole == "guru") {
      if (tokenController.text != guruToken) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Kode Akses Guru Salah!")));
        setState(() => isLoading = false);
        return;
      }
      if (selectedGuruBundle == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Pilih Spesialisasi Guru!")),
        );
        setState(() => isLoading = false);
        return;
      }
    }

    try {
      // 2. Create Auth User
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      String uid = userCredential.user!.uid;

      // 3. Save Role & Bundle to Firestore
      String? finalBundle;
      if (selectedRole == "guru" && selectedGuruBundle != null) {
        // 🛠️ FIX: Split by " (" to keep "Umum A" or "Umum B" intact
        finalBundle = selectedGuruBundle!.split(" (")[0].trim();
      }

      await FirebaseFirestore.instance.collection("users").doc(uid).set({
        "email": emailController.text.trim(),
        "role": selectedRole,
        "mapel": finalBundle,
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registrasi $selectedRole Berhasil!")),
        );
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message ?? "Error")));
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool showTokenField = selectedRole == "admin" || selectedRole == "guru";

    return Scaffold(
      appBar: AppBar(title: const Text("Buat Akun Baru")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.school, size: 80, color: Colors.blue),
            const SizedBox(height: 20),

            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 16),

            // ROLE SELECTOR
            DropdownButtonFormField<String>(
              value: selectedRole,
              decoration: const InputDecoration(
                labelText: "Daftar Sebagai",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: "siswa", child: Text("Siswa")),
                DropdownMenuItem(value: "guru", child: Text("Guru")),
                DropdownMenuItem(value: "admin", child: Text("Admin")),
              ],
              onChanged: (v) => setState(() {
                selectedRole = v!;
                tokenController.clear();
              }),
            ),

            // TEACHER BUNDLE SELECTOR
            if (selectedRole == "guru") ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedGuruBundle,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: "Spesialisasi (Bundle)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work),
                ),
                items: teacherBundles
                    .map(
                      (b) => DropdownMenuItem(
                        value: b,
                        child: Text(b, style: const TextStyle(fontSize: 13)),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => selectedGuruBundle = v),
              ),
            ],

            // SECRET TOKEN FIELD
            if (showTokenField) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.orange.shade50,
                child: TextField(
                  controller: tokenController,
                  decoration: InputDecoration(
                    labelText: "Kode Keamanan ${selectedRole.toUpperCase()}",
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : register,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Daftar Sekarang"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
