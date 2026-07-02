class StudentModel {
  String id; // Firestore doc ID (UID)
  String nis;
  String nama;
  String kelas;
  String jurusan;
  String? photoUrl; // 👈 Added this field

  StudentModel({
    required this.id,
    required this.nis,
    required this.nama,
    required this.kelas,
    required this.jurusan,
    this.photoUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      "nis": nis,
      "nama": nama,
      "kelas": kelas,
      "jurusan": jurusan,
      "photoUrl": photoUrl, // 👈 Included in map
    };
  }

  factory StudentModel.fromMap(String id, Map<String, dynamic> data) {
    return StudentModel(
      id: id,
      // Added '?? ""' (null safety) to prevent crashes if a field is missing
      nis: data["nis"] ?? "",
      nama: data["nama"] ?? "",
      kelas: data["kelas"] ?? "",
      jurusan: data["jurusan"] ?? "",
      photoUrl: data["photoUrl"], // 👈 Can be null, so no default value needed
    );
  }
}
