import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/upload_documents_view_model.dart';
import 'package:zemyora_doctor/features/wellness/register/model/wellness_profile_step3_model.dart';
import 'package:zemyora_doctor/features/wellness/register/repository/wellness_register_repository.dart';
import 'package:zemyora_doctor/features/wellness/register/view/wellness_profile_created_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class WellnessCoachingCredentialsViewModel extends ViewModel {
  final String phoneNumber;
  final bool isEdit;
  final WellnessRegisterRepository _repository;

  final TextEditingController certificateNameController =
      TextEditingController();
  final TextEditingController issuingOrgController = TextEditingController();

  String? _selectedYear;
  UploadedDocument? _coachingCertificate;
  UploadedDocument? _additionalTraining;
  bool _isConfirmed = false;

  WellnessCoachingCredentialsViewModel({
    this.phoneNumber = '',
    this.isEdit = false,
    WellnessRegisterRepository? repository,
  }) : _repository = repository ?? WellnessRegisterRepository();

  List<String> get yearOptions {
    final currentYear = DateTime.now().year;
    return List.generate(45, (i) => (currentYear - i).toString());
  }

  String? get selectedYear => _selectedYear;
  UploadedDocument? get coachingCertificate => _coachingCertificate;
  UploadedDocument? get additionalTraining => _additionalTraining;
  bool get isConfirmed => _isConfirmed;

  void setYear(String year) {
    _selectedYear = year;
    notifyListeners();
  }

  Future<void> pickCoachingCertificate() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      final picked = result.files.single;
      _coachingCertificate = UploadedDocument(
        name: picked.name,
        path: picked.path,
      );
      notifyListeners();
    }
  }

  void removeCoachingCertificate() {
    _coachingCertificate = null;
    notifyListeners();
  }

  Future<void> pickAdditionalTraining() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      final picked = result.files.single;
      _additionalTraining = UploadedDocument(
        name: picked.name,
        path: picked.path,
      );
      notifyListeners();
    }
  }

  void removeAdditionalTraining() {
    _additionalTraining = null;
    notifyListeners();
  }

  void toggleConfirmation() {
    _isConfirmed = !_isConfirmed;
    notifyListeners();
  }

  bool validate() {
    if (certificateNameController.text.trim().isEmpty) {
      showToast('Please enter certificate name', isError: true);
      return false;
    }
    if (issuingOrgController.text.trim().isEmpty) {
      showToast('Please enter issuing organisation', isError: true);
      return false;
    }
    if (_selectedYear == null || _selectedYear!.isEmpty) {
      showToast('Please select year of completion', isError: true);
      return false;
    }
    if (!isEdit &&
        (_coachingCertificate == null ||
            (_coachingCertificate!.path ?? '').isEmpty)) {
      showToast('Please upload your coaching certificate', isError: true);
      return false;
    }
    if (!isEdit && !_isConfirmed) {
      showToast(
        'Please confirm your details and agree to the non-clinical scope',
        isError: true,
      );
      return false;
    }
    return true;
  }

  Future<void> createCoachProfile(BuildContext context) async {
    if (isLoading) return;
    if (!validate()) return;

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveProfileStep3(
        request: WellnessProfileStep3RequestModel(
          phoneNumber: phoneNumber,
          certificateName: certificateNameController.text.trim(),
          issuingOrganisation: issuingOrgController.text.trim(),
          yearOfCompletion: _selectedYear ?? '',
          coachingCertificatePath: _coachingCertificate?.path,
          coachingCertificateName: _coachingCertificate?.name,
          additionalTrainingPath: _additionalTraining?.path,
          additionalTrainingName: _additionalTraining?.name,
          detailsConfirmed: isEdit ? true : _isConfirmed,
        ),
        onSuccess: (response) {
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          if (isEdit) {
            Navigator.pop(context, true);
            return;
          }
          Navigator.pushNamedAndRemoveUntil(
            context,
            WellnessProfileCreatedScreen.routeName,
            (route) => false,
            arguments: WellnessProfileCreatedParams(phoneNumber: phoneNumber),
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to save coaching credentials. Please try again.',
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
    issuingOrgController.dispose();
    super.dispose();
  }
}
