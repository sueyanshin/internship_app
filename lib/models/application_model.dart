import 'package:cloud_firestore/cloud_firestore.dart';

enum ApplicationStatus {
  pending("Pending"),
  reviewed("Reviewed"),
  shortlisted("Shortlisted"),
  accepted("Accepted"),
  rejected("Rejected");

  final String label;
  const new(this.label);

  static ApplicationStatus fromString(String? value) {
    return ApplicationStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => ApplicationStatus.pending,
    );
  }
}

class ApplicationModel {
  final String id;
  final String internshipId;
  final String employerId;
  final String studentId;

  final String companyName;
  final String jobTitle;
  final String studentName;
  final String studentEmail;
  final String? studentProfileUrl;

  final String? resumeUrl;
  final String? coverLetter;
  final ApplicationStatus status;
  final DateTime appliedAt;

  new({
    required this.id,
    required this.internshipId,
    required this.employerId,
    required this.studentId,
    required this.jobTitle,
    required this.companyName,
    required this.studentName,
    required this.studentEmail,
    required this.studentProfileUrl,
    this.resumeUrl,
    this.coverLetter,
    this.status = ApplicationStatus.pending,
    required this.appliedAt,
  });
  factory ApplicationModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return ApplicationModel(
      id: docId ?? map['id'] ?? '',
      internshipId: map['internshipId'] ?? '',
      employerId: map['employerId'] ?? '',
      studentId: map['studentId'] ?? '',
      jobTitle: map['jobTitle'] ?? '',
      companyName: map['companyName'] ?? '',
      studentName: map['studentName'] ?? '',
      studentEmail: map['studentEmail'] ?? '',
      studentProfileUrl: map['studentProfileUrl'],
      resumeUrl: map['resumeUrl'],
      coverLetter: map['coverLetter'],
      status: ApplicationStatus.fromString(map['status']),
      appliedAt: map['appliedAt'] is Timestamp
          ? (map['appliedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'internshipId': internshipId,
      'employerId': employerId,
      'studentId': studentId,
      'jobTitle': jobTitle,
      'companyName': companyName,
      'studentName': studentName,
      'studentEmail': studentEmail,
      if (studentProfileUrl != null) 'studentProfileUrl': studentProfileUrl,
      if (resumeUrl != null && resumeUrl!.isNotEmpty) 'resumeUrl': resumeUrl,
      if (coverLetter != null && coverLetter!.isNotEmpty)
        'coverLetter': coverLetter,
      'status': status.name,
      'appliedAt': Timestamp.fromDate(appliedAt),
    };
  }
}
