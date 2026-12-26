import 'package:zemyora_doctor/features/patients/view_model/patients_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum PatientProfileTab { overview, history, vault }

class PatientProfileViewModel extends ViewModel {
  final PatientItem patient;
  PatientProfileTab _selectedTab = PatientProfileTab.overview;

  PatientProfileViewModel({required this.patient});

  PatientProfileTab get selectedTab => _selectedTab;

  void setTab(PatientProfileTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }
}
