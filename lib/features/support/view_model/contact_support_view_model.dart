import 'package:flutter/material.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class ContactSupportViewModel extends ViewModel {
  static const List<String> availableTopics = [
    'Consultation & calls',
    'Payments & settlements',
    'Credentials & verification',
    'Availability & scheduling',
    'Technical issue',
    'Other',
  ];

  final TextEditingController referenceIdController = TextEditingController();
  final TextEditingController issueController = TextEditingController();

  String? _selectedTopic;
  String? _errorMessage;

  String? get selectedTopic => _selectedTopic;
  String? get errorMessage => _errorMessage;

  void setTopic(String topic) {
    _selectedTopic = topic;
    _errorMessage = null;
    notifyListeners();
  }

  void onIssueChanged(String _) {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  bool validate() {
    if (_selectedTopic == null || _selectedTopic!.isEmpty) {
      _errorMessage = 'Please select a topic';
      notifyListeners();
      return false;
    }
    if (issueController.text.trim().isEmpty) {
      _errorMessage = 'Please describe the issue';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    referenceIdController.dispose();
    issueController.dispose();
    super.dispose();
  }
}
