import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:zemyora_doctor/features/yoga/live_class/repository/yoga_live_class_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaCompletedSessionParams {
  final int id;
  final String title;
  final String dateLabel;
  final int bookedCount;
  final int attendedCount;
  final String durationLabel;
  final String recordingStatus;

  const YogaCompletedSessionParams({
    this.id = 0,
    this.title = '',
    this.dateLabel = '',
    this.bookedCount = 0,
    this.attendedCount = 0,
    this.durationLabel = '0m',
    this.recordingStatus = '',
  });
}

class YogaCompletedSessionViewModel extends ViewModel {
  final YogaCompletedSessionParams session;
  final YogaLiveClassRepository _repository;

  bool _recordingConfirmed = false;
  String _recordingStatus = '';
  File? _selectedRecordingFile;
  String? _selectedFileName;

  YogaCompletedSessionViewModel({
    required this.session,
    YogaLiveClassRepository? repository,
  }) : _repository = repository ?? YogaLiveClassRepository() {
    _recordingStatus = session.recordingStatus.toUpperCase();
    if (_recordingStatus == 'PENDING_APPROVAL' ||
        _recordingStatus == 'UPLOADED' ||
        _recordingStatus == 'CONFIRMED' ||
        _recordingStatus == 'PUBLISHED') {
      _recordingConfirmed = true;
    }
  }

  bool get recordingConfirmed => _recordingConfirmed;
  File? get selectedRecordingFile => _selectedRecordingFile;
  String? get selectedFileName => _selectedFileName;

  String get subtitle => session.dateLabel.isNotEmpty
      ? '${session.title} • ${session.dateLabel}'
      : session.title;

  String get attendanceSubtitle =>
      '${session.attendedCount} ${session.attendedCount == 1 ? 'learner' : 'learners'} attended';

  String get recordingSubtitle {
    if (_recordingConfirmed) {
      return 'Submitted for admin approval';
    }
    if (_selectedFileName != null && _selectedFileName!.isNotEmpty) {
      return 'Selected: $_selectedFileName';
    }
    switch (_recordingStatus) {
      case 'NOT_RECORDED':
        return 'Tap to select a recording video file';
      case 'READY_FOR_CONFIRMATION':
        return 'Recording ready • Tap to select video file';
      case 'PENDING_APPROVAL':
      case 'UPLOADED':
      case 'CONFIRMED':
        return 'Submitted for admin approval';
      default:
        return 'Recording ready for confirmation';
    }
  }

  Future<bool> pickRecordingFile() async {
    if (_recordingConfirmed || isLoading) return false;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );
    if (result != null && result.files.single.path != null) {
      _selectedRecordingFile = File(result.files.single.path!);
      _selectedFileName = result.files.single.name;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> confirmAndUploadRecording() async {
    if (_recordingConfirmed || isLoading || session.id <= 0) return;

    if (_selectedRecordingFile == null) {
      final picked = await pickRecordingFile();
      if (!picked || _selectedRecordingFile == null) {
        showToast('Please select a recording video file.', isError: true);
        return;
      }
    }

    isLoading = true;
    try {
      await _repository.confirmAndUploadRecording(
        sessionId: session.id,
        confirmConsent: true,
        recordingFile: _selectedRecordingFile,
        onSuccess: (response) {
          _recordingConfirmed = true;
          if (response.recordingStatus.isNotEmpty) {
            _recordingStatus = response.recordingStatus;
          }
          showToast(
            response.message.isNotEmpty
                ? response.message
                : 'Recording confirmed and submitted for admin approval.',
          );
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to upload recording.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to upload recording.', isError: true);
    } finally {
      isLoading = false;
    }
  }
}
