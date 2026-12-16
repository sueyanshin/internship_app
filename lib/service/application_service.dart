import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:job_app/models/application_model.dart';

class ApplicationService {
  final FirebaseFirestore _firestore;

  new({required this._firestore});

  CollectionReference<Map<String, dynamic>> get _applicationRef =>
      _firestore.collection("applications");

  Future<void> submitApplication(ApplicationModel application) async {
    final docId = '${application.internshipId}_${application.studentId}';
    final docRef = _applicationRef.doc(docId);

    final existing = await docRef.get();
    if (existing.exists) {
      throw Exception("You have already applied for this application");
    }

    final data = application.toMap()
      ..['id'] = docId
      ..['appliedAt'] = FieldValue.serverTimestamp();

    await docRef.set(data);
  }

  Stream<List<ApplicationModel>> getStudentApplications(String studentId) {
    return _applicationRef
        .where("studentId", isEqualTo: studentId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => ApplicationModel.fromMap(doc.data(), docId: doc.id))
              .toList();

          list.sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
          return list;
        });
  }

  Stream<List<ApplicationModel>> getEmploerApplications(String employerId) {
    return _applicationRef
        .where("employerId", isEqualTo: employerId)
        .snapshots()
        .map((snapshots) {
          final list = snapshots.docs
              .map((doc) => ApplicationModel.fromMap(doc.data(), docId: doc.id))
              .toList();

          list.sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
          return list;
        });
  }

  Future<void> updateApplicationStatus(
    String applicationId,
    ApplicationStatus status,
  ) async {
    await _applicationRef.doc(applicationId).update({'status': status.name});
  }
}
