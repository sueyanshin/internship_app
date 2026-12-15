import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:job_app/models/internship.dart';

class InternshipService {
  final FirebaseFirestore _firestore;

  new({required this._firestore});

  CollectionReference<Map<String, dynamic>> get _internshipRefs =>
      _firestore.collection("internships");

  /// create internship
  Future<String> createInternship(InternshipModel internship) async {
    final docRef = _internshipRefs.doc();
    final data = internship.toMap()
      ..['id'] = docRef.id
      ..['createdAt'] = FieldValue.serverTimestamp();

    await docRef.set(data);
    return docRef.id;
  }

  /// fetches internships posted by employer
  Stream<List<InternshipModel>> getEmployerIntenships(String employerId) {
    return _internshipRefs
        .where('employerId', isEqualTo: employerId)
        // .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => InternshipModel.fromMap(doc.data(), docId: doc.id))
              .toList(),
        )
        .handleError((error) {
          debugPrint("Firestore stream error: $error");
        });
  }

  /// fetches active internships for students
  Stream<List<InternshipModel>> getActiveInternship() {
    return _internshipRefs.where('isActive', isEqualTo: true).snapshots().map((
      snapshot,
    ) {
      final list = snapshot.docs
          .map((doc) => InternshipModel.fromMap(doc.data(), docId: doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// toggle active/closed status
  Future<void> toggleInternshipStatus(
    String internshipId,
    bool isActive,
  ) async {
    await _internshipRefs.doc(internshipId).update({'isActive': isActive});
  }

  // delete internship post
  Future<void> deleteInternship(String internshipId) async {
    await _internshipRefs.doc(internshipId).delete();
  }
}
