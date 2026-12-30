import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/profile/repository/yoga_profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaHelpSupportViewModel extends ViewModel {
  static const List<String> topicOptions = [
    'Class or recording issue',
    'Booking or schedule inquiry',
    'Payment & settlement',
    'Account & verification',
    'Other',
  ];

  final YogaProfileRepository _repository;
  final TextEditingController messageController = TextEditingController();
  String _selectedTopic = topicOptions.first;

  YogaHelpSupportViewModel({YogaProfileRepository? repository})
      : _repository = repository ?? YogaProfileRepository();

  String get selectedTopic => _selectedTopic;

  void setTopic(String value) {
    _selectedTopic = value;
    notifyListeners();
  }

  Future<void> sendSupportRequest(BuildContext context) async {
    if (isLoading) return;

    final body = messageController.text.trim();
    if (body.isEmpty) {
      showToast('Please describe your issue first.', isError: true);
      return;
    }

    isLoading = true;
    try {
      await _repository.sendSupportRequest(
        topic: _selectedTopic,
        message: body,
        onSuccess: (response) {
          final apiMsg = response['message']?.toString().trim();
          final toastText = (apiMsg != null &&
                  apiMsg.isNotEmpty &&
                  apiMsg != body)
              ? apiMsg
              : 'Support request sent successfully.';
          showToast(toastText);
          if (context.mounted) {
            Navigator.pop(context, true);
          }
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to send support request.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to send support request.', isError: true);
    } finally {
      isLoading = false;
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}
