import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/library/model/yoga_library_model.dart';
import 'package:zemyora_doctor/features/yoga/library/repository/yoga_library_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaContentReviewParams {
  final int? contentId;
  final YogaLibraryItemModel? item;
  final String? localMediaPath;
  final String title;
  final String category;
  final String level;
  final String durationLabel;
  final String sourceLabel;
  final String course;
  final String access;

  const YogaContentReviewParams({
    this.contentId,
    this.item,
    this.localMediaPath,
    this.title = '',
    this.category = '',
    this.level = '',
    this.durationLabel = '',
    this.sourceLabel = '',
    this.course = '',
    this.access = '',
  });
}

class YogaContentReviewViewModel extends ViewModel {
  final YogaContentReviewParams params;
  final YogaLibraryRepository _repository;
  YogaLibraryItemModel? _item;
  bool _isFetching = false;
  String? _errorMessage;

  YogaContentReviewViewModel({
    required this.params,
    YogaLibraryRepository? repository,
  })  : _repository = repository ?? YogaLibraryRepository(),
        _item = params.item;

  YogaLibraryItemModel? get item => _item;
  bool get isFetching => _isFetching;
  String? get errorMessage => _errorMessage;

  int get contentId => _item?.id ?? params.contentId ?? 0;
  String get title => _item?.title ?? params.title;
  String get description => _item?.description ?? '';
  String get category => _item?.categoryLabel ?? params.category;
  String get level => _item?.levelLabel ?? params.level;
  String get durationLabel {
    if (_item != null && _item!.durationMinutes > 0) {
      return '${_item!.durationMinutes} min';
    }
    return params.durationLabel;
  }

  String get sourceLabel => _item?.displayStatusLabel ?? params.sourceLabel;
  String get course => _item?.courseName ?? params.course;
  String get access => _item?.accessLabel ?? params.access;
  String get statusBadgeLabel => _item?.displayStatusLabel ?? 'Draft';
  String? get fileUrl => _item?.fileUrl;
  String? get localMediaPath => params.localMediaPath;

  bool get canSubmit =>
      _item == null || _item!.contentStatus == YogaContentStatus.draft;

  String get subtitle =>
      sourceLabel.isNotEmpty ? '$title • $sourceLabel' : title;

  String get categoryLevelTitle => [
        if (category.isNotEmpty) category,
        if (level.isNotEmpty) level,
      ].join(' • ');

  String get durationSourceSubtitle => [
        if (durationLabel.isNotEmpty) durationLabel,
        if (sourceLabel.isNotEmpty) sourceLabel,
      ].join(' • ');

  String get courseAccessSubtitle => [
        if (course.isNotEmpty) course,
        if (access.isNotEmpty) access,
      ].join(' • ');

  void applyUpdatedItem(YogaLibraryItemModel updated) {
    _item = updated;
    notifyListeners();
  }

  Future<void> fetchContentDetail({bool showLoader = true}) async {
    if (contentId <= 0) return;

    _errorMessage = null;
    if (showLoader) {
      _isFetching = true;
      notifyListeners();
    }

    try {
      await _repository.getContentDetail(
        id: contentId,
        onSuccess: (response) {
          _item = response;
          _errorMessage = null;
        },
        onError: (error) {
          _errorMessage = error.message ?? 'Unable to load content details.';
        },
      );
    } catch (_) {
      _errorMessage = 'Unable to load content details.';
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  Future<void> submitForApproval(BuildContext context) async {
    if (isLoading || contentId <= 0) return;

    isLoading = true;
    try {
      await _repository.submitForApproval(
        id: contentId,
        confirmConsent: true,
        onSuccess: (response) {
          _item = response;
          showToast(
            response.message ?? 'Content submitted for admin approval.',
          );
          if (context.mounted) {
            Navigator.pop(context, true);
          }
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to submit content for approval.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to submit content for approval.', isError: true);
    } finally {
      isLoading = false;
    }
  }
}
