import 'package:flutter/material.dart';
import 'package:job_app/models/internship.dart';
import 'package:job_app/service/internship_service.dart';

class InternshipPostProvider extends ChangeNotifier {
  final InternshipService _internshipService;

  new({required this._internshipService});

  // Dropdown and selector
  String? _selectedDepartment;
  String? _selectedPeriod;
  String? _selectedLocation;
  WorkType _selectedWorkType = WorkType.onSite;
  int _numberOfInterns = 1;
  bool _isCompanyInfoExpaned = false;

  // submission state
  bool _isSubmitting = false;
  String? _errorMessage;

  // getters
  String? get selectedDepartment => _selectedDepartment;
  String? get selectedPeriod => _selectedPeriod;
  String? get selectedLocation => _selectedLocation;
  WorkType get selectedWorkType => _selectedWorkType;
  int get numberOfInterns => _numberOfInterns;
  bool get isCompanyInfoExpaned => _isCompanyInfoExpaned;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  // setters
  void setDepartment(String? value) {
    if (_selectedDepartment != value) {
      _selectedDepartment = value;
      notifyListeners();
    }
  }

  void setPeriod(String? value) {
    if (_selectedPeriod != value) {
      _selectedPeriod = value;
      notifyListeners();
    }
  }

  void setLocation(String? value) {
    if (_selectedLocation != value) {
      _selectedLocation = value;
      notifyListeners();
    }
  }

  void setWorkType(WorkType type) {
    if (_selectedWorkType != type) {
      _selectedWorkType = type;
      notifyListeners();
    }
  }

  void incrementInterns() {
    _numberOfInterns++;
    notifyListeners();
  }

  void decrementInterns() {
    if (_numberOfInterns > 1) {
      _numberOfInterns--;
      notifyListeners();
    }
  }

  void toggleCompanyInfo() {
    _isCompanyInfoExpaned = !_isCompanyInfoExpaned;
    notifyListeners();
  }

  /// helper for , separated text into list
  List<String> _parseCommaSeparated(String rawText) {
    return rawText
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// validate and post internships
  Future<bool> postInternships({
    required String employerId,
    required String jobTitle,

    required String description,
    required String requirementsText,
    required String benefitsText,
    String? companyName,
    String? companyWebsite,
    String? companyDescription,
  }) async {
    if (_selectedPeriod == null || _selectedLocation == null) {
      _errorMessage = "Please select both internship peroid and location";
      notifyListeners();
      return false;
    }

    _isSubmitting = false;
    _errorMessage = null;
    notifyListeners();

    try {
      final internship = InternshipModel(
        id: '',
        employerId: employerId,
        jobTitle: jobTitle.trim(),
        department: _selectedDepartment,
        internshipPeriod: _selectedPeriod!,
        location: _selectedLocation!,
        workType: _selectedWorkType,
        numberOfInterns: _numberOfInterns,
        description: description.trim(),
        requirements: _parseCommaSeparated(requirementsText),
        benefits: _parseCommaSeparated(benefitsText),
        companyName: companyName?.trim().isEmpty == true
            ? null
            : companyName!.trim(),
        companyWebsite: companyWebsite?.trim().isEmpty == true
            ? null
            : companyWebsite!.trim(),
        companyDescription: companyDescription?.trim().isEmpty == true
            ? null
            : companyDescription!.trim(),
        createdAt: DateTime.now(),
      );

      await _internshipService.createInternship(internship);
      resetForm();
      return true;
    } catch (e) {
      _errorMessage = "Failed to publish intenship post: $e";
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void resetForm() {
    _selectedPeriod = null;
    _selectedDepartment = null;
    _selectedLocation = null;
    _selectedWorkType = WorkType.onSite;
    _numberOfInterns = 1;
    _isCompanyInfoExpaned = false;
    _errorMessage = null;
    notifyListeners();
  }
}
