import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/support/model/support_ticket_model.dart';
import 'package:zemyora_doctor/features/doctor/support/repository/support_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class SupportFaqItem {
  final IconData icon;
  final String question;
  final String subtitle;
  final String answer;

  const SupportFaqItem({
    required this.icon,
    required this.question,
    required this.subtitle,
    required this.answer,
  });
}

class HelpSupportViewModel extends ViewModel {
  final SupportRepository _repository;

  int? _expandedIndex;
  List<SupportTicketModel> _tickets = [];
  String? _errorMessage;

  HelpSupportViewModel({SupportRepository? repository})
      : _repository = repository ?? SupportRepository() {
    fetchTickets();
  }

  int? get expandedIndex => _expandedIndex;
  List<SupportTicketModel> get tickets => _tickets;
  String? get errorMessage => _errorMessage;

  final List<SupportFaqItem> faqs = const [
    SupportFaqItem(
      icon: Icons.calendar_today_outlined,
      question: 'How do I update availability?',
      subtitle: 'Practice settings and time slots',
      answer:
          'Go to Profile → Consultation settings or tap Manage availability on your Schedule screen to update working days, hours, and slot duration.',
    ),
    SupportFaqItem(
      icon: Icons.videocam_outlined,
      question: 'How do I join a consultation?',
      subtitle: 'Check video and audio connection',
      answer:
          'Open your upcoming consultation from Home or Schedule and tap Join consultation. Ensure camera and microphone permissions are enabled.',
    ),
    SupportFaqItem(
      icon: Icons.verified_user_outlined,
      question: 'How do I update credentials?',
      subtitle: 'Registration and documents',
      answer:
          'Navigate to Profile → Professional credentials to update your council registration number, expiry date, or supporting documents.',
    ),
    SupportFaqItem(
      icon: Icons.description_outlined,
      question: 'How do I send prescriptions?',
      subtitle: 'Finish the consultation record',
      answer:
          'During a live consultation, tap Write prescription to add formulations, review allergies, and electronically sign and send to the patient.',
    ),
  ];

  Future<void> fetchTickets() async {
    if (isLoading) return;
    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.getSupportTickets(
        onSuccess: (response) {
          _tickets = response.results;
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to load support requests.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String formatTicketDate(String iso) {
    if (iso.isEmpty) return '';
    final parsed = DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return iso;
    return DateFormat('d MMM yyyy • hh:mm a').format(parsed);
  }

  void toggleFaq(int index) {
    _expandedIndex = _expandedIndex == index ? null : index;
    notifyListeners();
  }
}
