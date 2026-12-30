import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/upload_documents_view_model.dart';
import 'package:zemyora_doctor/features/yoga/profile/repository/yoga_profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaProfileCredentialsViewModel extends ViewModel {
  static const List<String> primaryQualificationOptions = [
    'Certified yoga instructor',
    'RYT-200',
    'RYT-500',
    'Diploma in Yoga',
    'BSc / MSc Yoga',
  ];

  static const List<String> specialisationOptions = [
    'Hatha yoga',
    'Meditation',
    'Breathwork',
    'Vinyasa',
    'Ashtanga',
    'Yin yoga',
    'Restorative yoga',
    'Prenatal yoga',
  ];

  final YogaProfileRepository _repository;

  final TextEditingController certificateNameController =
      TextEditingController();
  final TextEditingController issuingInstituteController =
      TextEditingController();
  final TextEditingController certificateIdController = TextEditingController();

  String _primaryQualification = 'Certified yoga instructor';
  final List<String> _selectedSpecialisations = [];
  String _yearOfCompletion = DateTime.now().year.toString();
  UploadedDocument? _teachingCertificate;
  UploadedDocument? _additionalCertificate;
  bool _isConfirmed = false;
  bool _isFetching = false;

  YogaProfileCredentialsViewModel({YogaProfileRepository? repository})
      : _repository = repository ?? YogaProfileRepository();

  List<String> get yearOptions {
    final currentYear = DateTime.now().year;
    return List.generate(45, (i) => (currentYear - i).toString());
  }

  String get primaryQualification => _primaryQualification;
  List<String> get selectedSpecialisations =>
      List.unmodifiable(_selectedSpecialisations);
  String get formattedSpecialisations => _selectedSpecialisations.join(', ');
  String get yearOfCompletion => _yearOfCompletion;
  UploadedDocument? get teachingCertificate => _teachingCertificate;
  UploadedDocument? get additionalCertificate => _additionalCertificate;
  bool get isConfirmed => _isConfirmed;
  bool get isFetching => _isFetching;

  Future<void> fetchCredentials() async {
    _isFetching = true;
    notifyListeners();

    try {
      await _repository.getCredentials(
        onSuccess: (response) {
          if (response.primaryQualification.isNotEmpty) {
            _primaryQualification = response.primaryQualification;
          }
          _selectedSpecialisations
            ..clear()
            ..addAll(response.specialisations);
          certificateNameController.text = response.certificateName;
          issuingInstituteController.text = response.issuingInstitute;
          certificateIdController.text = response.certificateId;
          if (response.yearOfCompletion != null &&
              response.yearOfCompletion! > 0) {
            _yearOfCompletion = response.yearOfCompletion.toString();
          }
          _isConfirmed = response.detailsConfirmed;

          for (final doc in response.documents) {
            if (doc.docType == 'REGISTRATION_CERTIFICATE' &&
                doc.filename.isNotEmpty) {
              _teachingCertificate = UploadedDocument(name: doc.filename);
            } else if (doc.filename.isNotEmpty &&
                _additionalCertificate == null) {
              _additionalCertificate = UploadedDocument(name: doc.filename);
            }
          }
        },
        onError: (_) {
          // Allow user to fill and save credentials even if GET returns empty
        },
      );
    } catch (_) {
      // Handled silently so user can still submit
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  void setPrimaryQualification(String value) {
    _primaryQualification = value;
    notifyListeners();
  }

  void toggleSpecialisation(String value) {
    if (_selectedSpecialisations.contains(value)) {
      _selectedSpecialisations.remove(value);
    } else {
      _selectedSpecialisations.add(value);
    }
    notifyListeners();
  }

  void setYearOfCompletion(String year) {
    _yearOfCompletion = year;
    notifyListeners();
  }

  Future<void> pickTeachingCertificate() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      final picked = result.files.single;
      _teachingCertificate = UploadedDocument(
        name: picked.name,
        path: picked.path,
      );
      notifyListeners();
    }
  }

  void removeTeachingCertificate() {
    _teachingCertificate = null;
    notifyListeners();
  }

  Future<void> pickAdditionalCertificate() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      final picked = result.files.single;
      _additionalCertificate = UploadedDocument(
        name: picked.name,
        path: picked.path,
      );
      notifyListeners();
    }
  }

  void removeAdditionalCertificate() {
    _additionalCertificate = null;
    notifyListeners();
  }

  void toggleConfirmation() {
    _isConfirmed = !_isConfirmed;
    notifyListeners();
  }

  Future<void> saveCredentials(BuildContext context) async {
    if (isLoading) return;

    if (certificateNameController.text.trim().isEmpty) {
      showToast('Please enter certificate or qualification name', isError: true);
      return;
    }
    if (issuingInstituteController.text.trim().isEmpty) {
      showToast('Please enter issuing institute name', isError: true);
      return;
    }
    if (!_isConfirmed) {
      showToast(
        'Please confirm that the submitted details are accurate',
        isError: true,
      );
      return;
    }

    isLoading = true;
    try {
      final teachingFile = _teachingCertificate?.path != null
          ? File(_teachingCertificate!.path!)
          : null;
      final additionalFile = _additionalCertificate?.path != null
          ? File(_additionalCertificate!.path!)
          : null;

      await _repository.saveCredentials(
        primaryQualification: _primaryQualification,
        specialisations: formattedSpecialisations,
        certificateName: certificateNameController.text.trim(),
        issuingInstitute: issuingInstituteController.text.trim(),
        certificateId: certificateIdController.text.trim(),
        yearOfCompletion: _yearOfCompletion,
        detailsConfirmed: _isConfirmed,
        teachingCertificate: teachingFile,
        additionalCertificate: additionalFile,
        onSuccess: (response) {
          showToast(
            response.message ?? 'Teaching credentials saved successfully.',
          );
          if (context.mounted) {
            Navigator.pop(context, true);
          }
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to save teaching credentials.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to save teaching credentials.', isError: true);
    } finally {
      isLoading = false;
    }
  }

  @override
  void dispose() {
    certificateNameController.dispose();
    issuingInstituteController.dispose();
    certificateIdController.dispose();
    super.dispose();
  }
}
