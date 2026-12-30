import 'package:zemyora_doctor/features/yoga/library/model/yoga_library_model.dart';
import 'package:zemyora_doctor/features/yoga/library/repository/yoga_library_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

export 'package:zemyora_doctor/features/yoga/library/model/yoga_library_model.dart'
    show
        YogaContentStatus,
        YogaLibraryCounts,
        YogaLibraryFilter,
        YogaLibraryItemModel;

class YogaLibraryViewModel extends ViewModel {
  final YogaLibraryRepository _repository;

  YogaLibraryFilter _selectedFilter = YogaLibraryFilter.all;
  bool _showSubmittedBanner = false;
  bool _hasLoadedOnce = false;
  String? _errorMessage;

  List<YogaLibraryItemModel> _items = const [];
  YogaLibraryCounts _counts = const YogaLibraryCounts();

  YogaLibraryViewModel({YogaLibraryRepository? repository})
      : _repository = repository ?? YogaLibraryRepository();

  YogaLibraryFilter get selectedFilter => _selectedFilter;
  bool get showSubmittedBanner => _showSubmittedBanner;
  bool get hasLoadedOnce => _hasLoadedOnce;
  String? get errorMessage => _errorMessage;
  List<YogaLibraryItemModel> get items => _items;
  YogaLibraryCounts get counts => _counts;

  Future<void> fetchLibrary({bool showLoader = true}) async {
    _errorMessage = null;
    if (showLoader) {
      isLoading = true;
    }

    try {
      await _repository.getLibrary(
        tab: _selectedFilter.apiTab,
        onSuccess: (response) {
          _items = response.results;
          _counts = response.counts;
          _hasLoadedOnce = true;
          _errorMessage = null;
        },
        onError: (error) {
          _errorMessage = error.message ?? 'Unable to load library content.';
          _items = const [];
          _hasLoadedOnce = true;
        },
      );
    } catch (_) {
      _errorMessage = 'Unable to load library content.';
      _items = const [];
      _hasLoadedOnce = true;
    } finally {
      if (showLoader) {
        isLoading = false;
      } else {
        notifyListeners();
      }
    }
  }

  void setFilter(YogaLibraryFilter filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    notifyListeners();
    fetchLibrary();
  }

  void markContentSubmitted() {
    _showSubmittedBanner = true;
    notifyListeners();
    fetchLibrary(showLoader: false);
  }
}
