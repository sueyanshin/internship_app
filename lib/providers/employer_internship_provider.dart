import 'dart:async';

import 'package:flutter/material.dart';
import 'package:job_app/models/internship.dart';
import 'package:job_app/service/internship_service.dart';

class EmployerInternshipProvider extends ChangeNotifier {
  final InternshipService _internshipService;
  new({required this._internshipService});

  StreamSubscription<List<InternshipModel>>? _subscription;
  String? _currentEmployeeId;

  List<InternshipModel> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;

  // GETTERS for UI
  List<InternshipModel> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get activeCount => _posts.where((p) => p.isActive).length;
  InternshipModel? get latestPost => _posts.isNotEmpty ? _posts.first : null;

  List<InternshipModel> get activePosts =>
      _posts.where((p) => p.isActive).toList();
  List<InternshipModel> get closedPosts =>
      _posts.where((p) => !p.isActive).toList();

  void listenToEmployerInternship(String employerId) {
    if (employerId.isEmpty || _currentEmployeeId == employerId) return;

    _currentEmployeeId = employerId;
    _isLoading = true;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _internshipService
        .getEmployerIntenships(employerId)
        .listen(
          (data) {
            _posts = data;
            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (error) {
            _isLoading = false;
            _errorMessage = error.toString();
            notifyListeners();
          },
        );
  }

  Future<void> toggleStatus(String internshipId, bool isActive) async {
    await _internshipService.toggleInternshipStatus(internshipId, isActive);
  }

  Future<void> deleteInternship(String internshipId) async {
    await _internshipService.deleteInternship(internshipId);
  }

  void clear() {
    _subscription?.cancel();
    _subscription = null;
    _currentEmployeeId = null;
    _posts = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
