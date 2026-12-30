import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/support/model/support_ticket_model.dart';
import 'package:zemyora_doctor/features/doctor/support/repository/support_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class ContactSupportViewModel extends ViewModel {
  final SupportRepository _repository;

  ContactSupportViewModel({SupportRepository? repository})
      : _repository = repository ?? SupportRepository();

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

  Future<bool> submitSupportRequest() async {
    if (isLoading) return false;
    if (!validate()) return false;

    final refId = referenceIdController.text.trim();
    final subject = refId.isNotEmpty
        ? '${_selectedTopic!} ($refId)'
        : _selectedTopic!;

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    bool succeeded = false;
    try {
      await _repository.createSupportTicket(
        request: CreateSupportRequestModel(
          subject: subject,
          message: issueController.text.trim(),
        ),
        onSuccess: (response) {
          succeeded = true;
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Support request submitted successfully.',
          );
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to submit support request.';
          showToast(_errorMessage!, isError: true);
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return succeeded;
  }

  @override
  void dispose() {
    referenceIdController.dispose();
    issueController.dispose();
    super.dispose();
  }
}
