import 'package:cloud_firestore/cloud_firestore.dart';

enum WorkType {
  onSite('On-Site'),
  remote('Remote'),
  hybrid('Hybrid');

  final String label;
  const WorkType(this.label);

  static WorkType fromString(String? value) {
    return WorkType.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => WorkType.onSite,
    );
  }
}

class InternshipModel {
  final String id;
  final String employerId;

  // job details
  final String jobTitle;
  final String? department;
  final String internshipPeriod;
  final String location;
  final WorkType workType;
  final int numberOfInterns;

  // description
  final String description;
  final List<String> requirements;
  final List<String> responsibilities;
  final List<String> benefits;

  // company info (optional)
  final String? companyName;
  final String? companyLogoUrl;
  final String? companyWebsite;
  final String? companyDescription;
  final List<String>? images;

  // Metadata
  final bool isActive;
  final DateTime createdAt;

  new({
    required this.id,
    required this.employerId,
    required this.jobTitle,
    this.department,
    required this.internshipPeriod,
    required this.location,
    required this.workType,
    this.numberOfInterns = 1,
    required this.description,
    this.requirements = const [],
    this.responsibilities = const [],
    this.benefits = const [],
    this.companyName,
    this.companyLogoUrl,
    this.companyWebsite,
    this.companyDescription,
    this.images = const [],
    this.isActive = true,
    required this.createdAt,
  });

  factory InternshipModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return InternshipModel(
      id: docId ?? map['id'] ?? '',
      employerId: map['employerId'] ?? '',
      jobTitle: map['jobTitle'] ?? '',
      department: map['department'],
      internshipPeriod: map['internshipPeriod'] ?? '',
      location: map['location'] ?? '',
      workType: WorkType.fromString(map['workType']),
      numberOfInterns: map['numberOfInterns'] ?? 1,
      description: map['description'] ?? '',
      requirements: List<String>.from(map['requirements'] ?? []),
      benefits: List<String>.from(map['benefits'] ?? []),
      companyName: map['companyName'],
      companyLogoUrl: map['companyLogoUrl'],
      companyWebsite: map['companyWebsite'],
      companyDescription: map['companyDescription'],
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
                DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employerId': employerId,
      'jobTitle': jobTitle,
      if (department != null && department!.isNotEmpty)
        'department': department,
      'internshipPeriod': internshipPeriod,
      'location': location,
      'workType': workType.name,
      'numberOfInterns': numberOfInterns,
      'description': description,
      'requirements': requirements,
      'benefits': benefits,
      if (companyName != null) 'companyName': companyName,
      if (companyLogoUrl != null) 'companyLogoUrl': companyLogoUrl,
      if (companyWebsite != null) 'companyWebsite': companyWebsite,
      if (companyDescription != null) 'companyDescription': companyDescription,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class Course {
  final String title;
  final String company;
  final String duration;
  final String level;
  final String imageUrl;

  new({
    required this.title,
    required this.company,
    required this.duration,
    required this.level,
    required this.imageUrl,
  });
}
