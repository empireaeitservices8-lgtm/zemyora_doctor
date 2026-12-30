import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class ConsultationNotesViewModel extends ViewModel {
  final PatientItem patient;
  final String dateLabel;

  final TextEditingController chiefComplaintController =
      TextEditingController();
  final TextEditingController observationsController = TextEditingController();
  final TextEditingController assessmentController = TextEditingController();
  final TextEditingController adviceController = TextEditingController();

  bool _isSaved = false;

  ConsultationNotesViewModel({
    required this.patient,
    String? dateLabel,
  }) : dateLabel = dateLabel ?? DateFormat('d MMMM').format(DateTime.now());

  bool get isSaved => _isSaved;
  String get statusLabel => _isSaved ? 'Saved' : 'Draft';
  String get subtitle => '${patient.name} • $dateLabel';

  void saveNotes(BuildContext context) {
    _isSaved = true;
    notifyListeners();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Consultation notes saved')),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    chiefComplaintController.dispose();
    observationsController.dispose();
    assessmentController.dispose();
    adviceController.dispose();
    super.dispose();
  }
}
