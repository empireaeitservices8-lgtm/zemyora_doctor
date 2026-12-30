import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/library/model/yoga_library_model.dart';
import 'package:zemyora_doctor/features/yoga/library/repository/yoga_library_repository.dart';
import 'package:zemyora_doctor/features/yoga/library/view/yoga_content_review_screen.dart';
import 'package:zemyora_doctor/features/yoga/library/view_model/yoga_content_review_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaUploadContentViewModel extends ViewModel {
  static const List<String> categoryOptions = [
    'Yoga',
    'Meditation',
    'Breathing',
    'Pranayama',
    'Mindfulness',
  ];

  static const List<String> levelOptions = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'All levels',
  ];

  static const List<String> courseOptions = [
    '7-Day Gentle Wellness Journey',
    'Morning Mindfulness Series',
    'Breathwork Foundations',
    'Standalone practice',
  ];

  static const List<String> accessOptions = [
    'Eligible members and bookings',
    'All learners (Free)',
    'All Zemyora members',
    'Booked learners only',
  ];

  final bool isEdit;
  final YogaLibraryItemModel? existingItem;
  final YogaLibraryRepository _repository;
  final TextEditingController titleController;
  final TextEditingController descriptionController;

  String? _mediaFileName;
  String? _mediaFilePath;
  String _selectedCategory = 'Yoga';
  String _selectedLevel = 'Beginner';
  String _selectedCourse = '7-Day Gentle Wellness Journey';
  String _selectedAccess = 'Eligible members and bookings';

  YogaUploadContentViewModel({
    this.isEdit = false,
    String initialTitle = '',
    this.existingItem,
    YogaLibraryRepository? repository,
  })  : _repository = repository ?? YogaLibraryRepository(),
        titleController = TextEditingController(
          text: existingItem?.title.isNotEmpty == true
              ? existingItem!.title
              : initialTitle,
        ),
        descriptionController = TextEditingController(
          text: existingItem?.description ?? '',
        ) {
    if (existingItem != null) {
      if (existingItem!.categoryLabel.isNotEmpty) {
        _selectedCategory = existingItem!.categoryLabel;
      }
      if (existingItem!.levelLabel.isNotEmpty) {
        _selectedLevel = existingItem!.levelLabel;
      }
      if (existingItem!.courseName.isNotEmpty) {
        _selectedCourse = existingItem!.courseName;
      }
      if (existingItem!.accessLabel.isNotEmpty) {
        _selectedAccess = existingItem!.accessLabel;
      }
    }
  }

  String? get mediaFileName => _mediaFileName;
  String? get mediaFilePath => _mediaFilePath;
  String get selectedCategory => _selectedCategory;
  String get selectedLevel => _selectedLevel;
  String get selectedCourse => _selectedCourse;
  String get selectedAccess => _selectedAccess;

  Future<void> pickMediaFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mov', 'mp3', 'm4a', 'wav', 'aac'],
    );
    if (result != null && result.files.isNotEmpty) {
      final picked = result.files.single;
      _mediaFileName = picked.name;
      _mediaFilePath = picked.path;
      notifyListeners();
    }
  }

  void clearMediaFile() {
    _mediaFileName = null;
    _mediaFilePath = null;
    notifyListeners();
  }

  void setCategory(String value) {
    _selectedCategory = value;
    notifyListeners();
  }

  void setLevel(String value) {
    _selectedLevel = value;
    notifyListeners();
  }

  void setCourse(String value) {
    _selectedCourse = value;
    notifyListeners();
  }

  void setAccess(String value) {
    _selectedAccess = value;
    notifyListeners();
  }

  Future<void> reviewContent(BuildContext context) async {
    if (isLoading) return;

    if (!isEdit && (_mediaFilePath == null || _mediaFilePath!.isEmpty)) {
      showToast('Please select a video or audio file', isError: true);
      return;
    }

    if (titleController.text.trim().isEmpty) {
      showToast('Please enter a content title', isError: true);
      return;
    }

    if (isEdit && existingItem != null && existingItem!.id > 0) {
      isLoading = true;
      try {
        await _repository.updateContent(
          id: existingItem!.id,
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          level: _selectedLevel,
          courseName: _selectedCourse,
          access: _selectedAccess,
          category: _selectedCategory,
          durationMinutes: existingItem!.durationMinutes > 0
              ? existingItem!.durationMinutes
              : null,
          onSuccess: (response) {
            showToast(
              response.message ?? 'Content updated successfully.',
            );
            if (context.mounted) {
              Navigator.pop(context, response);
            }
          },
          onError: (error) {
            showToast(
              error.message ?? 'Unable to update content.',
              isError: true,
            );
          },
        );
      } catch (_) {
        showToast('Unable to update content.', isError: true);
      } finally {
        isLoading = false;
      }
      return;
    }

    isLoading = true;
    YogaLibraryItemModel? uploaded;

    try {
      await _repository.uploadContent(
        title: titleController.text.trim(),
        category: _selectedCategory,
        level: _selectedLevel,
        courseName: _selectedCourse,
        access: _selectedAccess,
        description: descriptionController.text.trim(),
        mediaFile:
            _mediaFilePath != null ? File(_mediaFilePath!) : null,
        onSuccess: (response) {
          uploaded = response;
          showToast(
            response.message ??
                'Content saved as draft. Review and submit for approval.',
          );
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to upload content.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to upload content.', isError: true);
    } finally {
      isLoading = false;
    }

    if (uploaded == null || !context.mounted) return;

    final submitted = await Navigator.pushNamed(
      context,
      YogaContentReviewScreen.routeName,
      arguments: YogaContentReviewParams(
        contentId: uploaded!.id,
        item: uploaded,
        localMediaPath: _mediaFilePath,
        title: uploaded!.title,
        category: uploaded!.categoryLabel,
        level: uploaded!.levelLabel,
        durationLabel: uploaded!.durationMinutes > 0
            ? '${uploaded!.durationMinutes} min'
            : '',
        sourceLabel: uploaded!.displayStatusLabel,
        course: uploaded!.courseName,
        access: uploaded!.accessLabel,
      ),
    );
    if (context.mounted) {
      Navigator.pop(context, submitted == true ? true : 'draft_saved');
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
