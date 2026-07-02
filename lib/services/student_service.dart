import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

class StudentService {
  final CollectionReference students = FirebaseFirestore.instance.collection(
    'students',
  );

  /// CREATE
  Future<void> addStudent(StudentModel student) async {
    // SYNC FIX: If the model already has an ID (like a UID), use it.
    // Otherwise, let Firestore generate a random one (for manual entries).
    if (student.id.isNotEmpty) {
      await students.doc(student.id).set(student.toMap());
    } else {
      await students.add(student.toMap());
    }
  }

  /// UPDATE
  Future<void> updateStudent(StudentModel student) async {
    // Uses the ID from the model to find the correct document
    await students.doc(student.id).update(student.toMap());
  }

  /// DELETE
  Future<void> deleteStudent(String id) async {
    await students.doc(id).delete();
  }

  /// READ (Stream)
  Stream<List<StudentModel>> getStudents() {
    return students.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // SYNC CHECK: This automatically uses the updated 'fromMap'
        // in your StudentModel, so 'photoUrl' is handled correctly.
        return StudentModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }
}
