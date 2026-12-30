import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/main_page/view/main_page_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum DocumentUploadType {
  registrationCertificate,
  qualificationCertificate,
  identityDocument,
}

class UploadedDocument {
  final String name;
  final String? path;

  const UploadedDocument({
    required this.name,
    this.path,
  });

  bool get isImage {
    final lower = name.toLowerCase();
    return path != null &&
        (lower.endsWith('.jpg') ||
            lower.endsWith('.jpeg') ||
            lower.endsWith('.png'));
  }
}

class CreateProfileUploadDocumentsViewModel extends ViewModel {
  UploadedDocument? _registrationCertificate;
  UploadedDocument? _qualificationCertificate;
  UploadedDocument? _identityDocument;
  bool _isConfirmed = false;
  String? _errorMessage;

  UploadedDocument? get registrationCertificate => _registrationCertificate;
  UploadedDocument? get qualificationCertificate => _qualificationCertificate;
  UploadedDocument? get identityDocument => _identityDocument;
  bool get isConfirmed => _isConfirmed;
  String? get errorMessage => _errorMessage;

  Future<void> pickDocument(DocumentUploadType type) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      final picked = result.files.single;
      final doc = UploadedDocument(
        name: picked.name,
        path: picked.path,
      );
      switch (type) {
        case DocumentUploadType.registrationCertificate:
          _registrationCertificate = doc;
          break;
        case DocumentUploadType.qualificationCertificate:
          _qualificationCertificate = doc;
          break;
        case DocumentUploadType.identityDocument:
          _identityDocument = doc;
          break;
      }
      _errorMessage = null;
      notifyListeners();
    }
  }

  void removeDocument(DocumentUploadType type) {
    switch (type) {
      case DocumentUploadType.registrationCertificate:
        _registrationCertificate = null;
        break;
      case DocumentUploadType.qualificationCertificate:
        _qualificationCertificate = null;
        break;
      case DocumentUploadType.identityDocument:
        _identityDocument = null;
        break;
    }
    notifyListeners();
  }

  void toggleConfirmation() {
    _isConfirmed = !_isConfirmed;
    if (_errorMessage != null) {
      _errorMessage = null;
    }
    notifyListeners();
  }

  bool validate() {
    if (_registrationCertificate == null) {
      _errorMessage = 'Please upload your registration certificate';
      notifyListeners();
      return false;
    }
    if (_qualificationCertificate == null) {
      _errorMessage = 'Please upload your qualification certificate';
      notifyListeners();
      return false;
    }
    if (_identityDocument == null) {
      _errorMessage = 'Please upload your identity document';
      notifyListeners();
      return false;
    }
    if (!_isConfirmed) {
      _errorMessage = 'Please confirm that the details provided are accurate';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  void submitProfile(BuildContext context) {
    if (!validate()) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      MainPageScreen.routeName,
      (route) => false,
    );
  }
}
