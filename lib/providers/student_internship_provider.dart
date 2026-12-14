import 'dart:async';

import 'package:flutter/material.dart';
import 'package:job_app/models/internship.dart';
import 'package:job_app/service/internship_service.dart';

class StudentInternshipProvider extends ChangeNotifier {
  final InternshipService _internshipService;
  new({required this._internshipService});

  StreamSubscription<List<InternshipModel>>? _subscription;

  List<InternshipModel> _internships = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<InternshipModel> get internships => _internships;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<InternshipModel> get recentInternships => _internships.length >= 3
      ? _internships.take(3).toList()
      : _internships.toList();

  void listenToActiveInternships() {
    if (_subscription != null) return;

    _isLoading = false;
    notifyListeners();

    _subscription = _internshipService.getActiveIntenship().listen(
      (data) {
        _internships = data;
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

  void clear() {
    _subscription?.cancel();
    _subscription = null;
    _internships = [];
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
