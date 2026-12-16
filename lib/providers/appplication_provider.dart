import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:job_app/models/application_model.dart';
import 'package:job_app/models/internship.dart';
import 'package:job_app/models/user_model.dart';
import 'package:job_app/service/application_service.dart';

class ApplicationProvider extends ChangeNotifier {
  final ApplicationService _applicationService;

  new({required this._applicationService});

  // Student
  StreamSubscription<List<ApplicationModel>>? _studentSubscription;
  String? _currentStudentId;

  List<ApplicationModel> _studentApplications = [];
  bool _isSubmitting = false;
  String? _errorMessage;

  List<ApplicationModel> get studentApplications => _studentApplications;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  List<ApplicationModel> get activeApplications => _studentApplications
      .where(
        (app) =>
            app.status == ApplicationStatus.pending ||
            app.status == ApplicationStatus.reviewed ||
            app.status == ApplicationStatus.shortlisted,
      )
      .toList();

  List<ApplicationModel> get completedApplication => _studentApplications
      .where(
        (app) =>
            app.status == ApplicationStatus.rejected ||
            app.status == ApplicationStatus.accepted,
      )
      .toList();

  // employer
  StreamSubscription<List<ApplicationModel>>? _employerSubscription;
  String? _currentEmployerId;
  List<ApplicationModel> _employerApplications = [];

  List<ApplicationModel> get employerApplications => _employerApplications;

  List<ApplicationModel> get pendingEmployerApplications =>
      _employerApplications
          .where(
            (application) =>
                application.status == ApplicationStatus.accepted ||
                application.status == ApplicationStatus.rejected,
          )
          .toList();

  /// Optional: filter applicants for a specific internship post
  List<ApplicationModel> applicationsForInternship(String internshipId) {
    return _employerApplications
        .where((app) => app.internshipId == internshipId)
        .toList();
  }

  /// check aleady applied
  bool hasApplied(String internshipId) {
    return studentApplications.any((app) => app.internshipId == internshipId);
  }

  void listenToStudentApplications(String studentId) {
    if (studentId.isEmpty || _currentStudentId == studentId) return;

    _currentStudentId = studentId;
    _studentSubscription?.cancel();
    _studentSubscription = _applicationService
        .getStudentApplications(studentId)
        .listen(
          (data) {
            _studentApplications = data;
            notifyListeners();
          },
          onError: (e) {
            _studentSubscription = null;
            _currentStudentId = null;
            debugPrint('Student applications stream error: $e');
            notifyListeners();
          },
        );
  }

  Future<bool> applyInternship({
    required InternshipModel internship,
    required UserModel student,
    String? resumeUrl,
    String? coverLetter,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final application = ApplicationModel(
        id: '',
        internshipId: internship.id,
        employerId: internship.employerId,
        studentId: student.uid,
        jobTitle: internship.jobTitle,
        companyName: internship.companyName ?? 'Company',
        studentName: student.name,
        studentEmail: student.email,
        studentProfileUrl: student.profileUrl,
        resumeUrl: resumeUrl?.trim(),
        coverLetter: coverLetter?.trim(),
        appliedAt: DateTime.now(),
      );
      await _applicationService.submitApplication(application);
      if (!hasApplied(internship.id)) {
        _studentApplications = [application, ..._studentApplications];
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void listenToEmployerApplications(String employerId) {
    if (employerId.isEmpty || _currentEmployerId == employerId) return;

    _currentEmployerId = employerId;
    _employerSubscription?.cancel();
    _employerSubscription = _applicationService
        .getEmploerApplications(employerId)
        .listen(
          (data) {
            _employerApplications = data;
            notifyListeners();
          },
          onError: (e) {
            _employerSubscription = null;
            _currentEmployerId = null;
            debugPrint('Employer applications stream error: $e');
          },
        );
  }

  Future<void> updateStatus(
    String applicationId,
    ApplicationStatus status,
  ) async {
    await _applicationService.updateApplicationStatus(applicationId, status);
  }

  void clear() {
    _studentSubscription?.cancel();
    _studentSubscription = null;
    _currentStudentId = null;
    _studentApplications = [];

    _employerSubscription?.cancel();
    _employerSubscription = null;
    _currentEmployerId = null;
    _employerApplications = [];
    _isSubmitting = false;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _studentSubscription?.cancel();
    _employerSubscription?.cancel();
    super.dispose();
  }
}
