import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/upload_documents_view_model.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_profile_step3_model.dart';
import 'package:zemyora_doctor/features/yoga/register/repository/yoga_register_repository.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_teaching_preferences_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaTeachingCredentialsViewModel extends ViewModel {
  final String phoneNumber;
  final YogaRegisterRepository _repository;

  final TextEditingController certificateNameController =
      TextEditingController();
  final TextEditingController issuingInstituteController =
      TextEditingController();
  final TextEditingController certificateIdController = TextEditingController();

  String? _yearOfCompletion;
  UploadedDocument? _teachingCertificate;
  UploadedDocument? _additionalCertificate;
  bool _isConfirmed = false;

  YogaTeachingCredentialsViewModel({
    this.phoneNumber = '',
    YogaRegisterRepository? repository,
  }) : _repository = repository ?? YogaRegisterRepository();

  List<String> get yearOptions {
    final currentYear = DateTime.now().year;
    return List.generate(45, (i) => (currentYear - i).toString());
  }

  String? get yearOfCompletion => _yearOfCompletion;
  UploadedDocument? get teachingCertificate => _teachingCertificate;
  UploadedDocument? get additionalCertificate => _additionalCertificate;
  bool get isConfirmed => _isConfirmed;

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

  bool validate() {
    if (certificateNameController.text.trim().isEmpty) {
      showToast('Please enter certificate or qualification name', isError: true);
      return false;
    }
    if (issuingInstituteController.text.trim().isEmpty) {
      showToast('Please enter issuing institute name', isError: true);
      return false;
    }
    if (_yearOfCompletion == null || _yearOfCompletion!.isEmpty) {
      showToast('Please select year of completion', isError: true);
      return false;
    }
    if (!_isConfirmed) {
      showToast(
        'Please confirm that the qualifications and documents provided are accurate',
        isError: true,
      );
      return false;
    }
    return true;
  }

  Future<void> onContinue(BuildContext context) async {
    if (isLoading) return;
    if (!validate()) return;

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveProfileStep3(
        request: YogaProfileStep3RequestModel(
          phoneNumber: phoneNumber,
          certificateName: certificateNameController.text.trim(),
          issuingInstitute: issuingInstituteController.text.trim(),
          certificateId: certificateIdController.text.trim(),
          yearOfCompletion: _yearOfCompletion,
          detailsConfirmed: _isConfirmed,
          teachingCertificatePath: _teachingCertificate?.path,
          additionalCertificatePath: _additionalCertificate?.path,
        ),
        onSuccess: (response) {
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          Navigator.pushNamed(
            context,
            YogaTeachingPreferencesScreen.routeName,
            arguments: YogaTeachingPreferencesParams(
              phoneNumber: phoneNumber,
            ),
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save teaching credentials. Please try again.',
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
    certificateNameController.dispose();
    issuingInstituteController.dispose();
    certificateIdController.dispose();
    super.dispose();
  }
}
