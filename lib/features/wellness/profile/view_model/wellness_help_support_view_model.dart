import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/wellness/profile/repository/wellness_profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WellnessHelpSupportViewModel extends ViewModel {
  static const List<String> topicOptions = [
    'Booking or programme issue',
    'Client check-in or progress',
    'Fees & settlement',
    'Account & verification',
    'Other',
  ];

  final WellnessProfileRepository _repository;
  final TextEditingController messageController = TextEditingController();
  String _selectedTopic = topicOptions.first;

  WellnessHelpSupportViewModel({WellnessProfileRepository? repository})
      : _repository = repository ?? WellnessProfileRepository();

  String get selectedTopic => _selectedTopic;

  void setTopic(String value) {
    _selectedTopic = value;
    notifyListeners();
  }

  Future<void> sendSupportRequest(BuildContext context) async {
    if (isLoading) return;
    final msg = messageController.text.trim();
    if (msg.isEmpty) {
      showToast('Please describe your issue first.', isError: true);
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      await _repository.submitSupportRequest(
        topic: _selectedTopic,
        message: msg,
        onSuccess: (_) {
          if (!context.mounted) return;
          showToast('Support request sent successfully.');
          Navigator.pop(context, true);
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to send support request. Please try again.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}
