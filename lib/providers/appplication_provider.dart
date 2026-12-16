import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:googleapis/securitycenter/v1.dart';
import 'package:job_app/models/application_model.dart';
import 'package:job_app/models/internship.dart';
import 'package:job_app/models/user_model.dart';
import 'package:job_app/service/application_service.dart';

class ApplicationProvider extends ChangeNotifier {
  final ApplicationService _applicationService;

  new({required this._applicationService});

  StreamSubscription<List<ApplicationModel>>? _subscription;
  String? _currentStudentId;

  List<ApplicationModel> _myApplications = [];
  bool _isSubmitting = false;
  String? _errorMessage;

  List<ApplicationModel> get myApplications => _myApplications;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  List<ApplicationModel> get activeApplications => _myApplications
      .where(
        (app) =>
            app.status == ApplicationStatus.pending ||
            app.status == ApplicationStatus.reviewed ||
            app.status == ApplicationStatus.shortlisted,
      )
      .toList();

  List<ApplicationModel> get completedApplication => _myApplications
      .where(
        (app) =>
            app.status == ApplicationStatus.rejected ||
            app.status == ApplicationStatus.accepted,
      )
      .toList();

  /// check aleady applied
  bool hasApplied(String internshipId) {
    return myApplications.any((app) => app.internshipId == internshipId);
  }

  void listenToStudentApplications(String studentId) {
    if (studentId.isEmpty || _currentStudentId == studentId) return;

    _currentStudentId = studentId;
    _subscription?.cancel();
    _subscription = _applicationService
        .getStudentApplications(studentId)
        .listen(
          (data) {
            _myApplications = data;
            notifyListeners();
          },
          onError: (e) {
            _subscription = null;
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
        _myApplications = [application, ..._myApplications];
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

  void clear() {
    _subscription?.cancel();
    _subscription = null;
    _currentStudentId = null;
    _myApplications = [];
    _isSubmitting = false;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
