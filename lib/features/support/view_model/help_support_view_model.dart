import 'package:flutter/material.dart';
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
  int? _expandedIndex;

  int? get expandedIndex => _expandedIndex;

  final List<SupportFaqItem> faqs = const [
    SupportFaqItem(
      icon: Icons.calendar_today_outlined,
      question: 'How do I update availability?',
      subtitle: 'Practice settings and time slots',
      answer:
          'Go to Profile → Consultation settings or tap Set availability on your Schedule screen to update working days, hours, and slot duration.',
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

  void toggleFaq(int index) {
    _expandedIndex = _expandedIndex == index ? null : index;
    notifyListeners();
  }
}
