import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/register/view/profile_created_screen.dart';
import 'package:zemyora_doctor/features/register/view_model/upload_documents_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class InternationalCredentialsViewModel extends ViewModel {
  final TextEditingController licenceNumberController = TextEditingController();

  String _countryOfPractice = 'India';
  String? _selectedJurisdiction;
  UploadedDocument? _supportingDocument;

  static const List<String> availableCountries = [
    'India',
    'United Arab Emirates',
    'United Kingdom',
    'United States',
    'Singapore',
    'Australia',
  ];

  static const List<String> availableJurisdictions = [
    'United Arab Emirates (DHA / MOH)',
    'United Kingdom',
    'United States',
    'Singapore',
    'Australia',
    'European Union',
    'None',
  ];

  String get countryOfPractice => _countryOfPractice;
  String? get selectedJurisdiction => _selectedJurisdiction;
  UploadedDocument? get supportingDocument => _supportingDocument;

  void setCountryOfPractice(String value) {
    _countryOfPractice = value;
    notifyListeners();
  }

  void setJurisdiction(String value) {
    _selectedJurisdiction = value;
    notifyListeners();
  }

  Future<void> pickSupportingDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      final picked = result.files.single;
      _supportingDocument = UploadedDocument(
        name: picked.name,
        path: picked.path,
      );
      notifyListeners();
    }
  }

  void removeSupportingDocument() {
    _supportingDocument = null;
    notifyListeners();
  }

  void completeRegistration(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      ProfileCreatedScreen.routeName,
      (route) => false,
    );
  }

  @override
  void dispose() {
    licenceNumberController.dispose();
    super.dispose();
  }
}
