import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/wellness/clients/model/wellness_clients_model.dart';
import 'package:zemyora_doctor/features/wellness/clients/repository/wellness_clients_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

enum WellnessClientsTab { all, active }

class WellnessClientItem {
  final int id;
  final String name;
  final String initials;
  final String programmeName;
  final String statusCaption;
  final bool isActiveClient;

  const WellnessClientItem({
    required this.id,
    required this.name,
    required this.initials,
    required this.programmeName,
    required this.statusCaption,
    required this.isActiveClient,
  });
}

class WellnessClientsViewModel extends ViewModel {
  final WellnessClientsRepository _repository;
  final TextEditingController searchController = TextEditingController();

  WellnessClientsTab _selectedTab = WellnessClientsTab.all;
  String _searchQuery = '';
  int _allCount = 0;
  int _activeCount = 0;
  List<WellnessClientItem> _clients = const [];
  Timer? _debounce;

  WellnessClientsViewModel({WellnessClientsRepository? repository})
      : _repository = repository ?? WellnessClientsRepository();

  WellnessClientsTab get selectedTab => _selectedTab;
  int get allCount => _allCount;
  int get activeCount => _activeCount;

  String get sectionTitle =>
      _selectedTab == WellnessClientsTab.all ? 'All clients' : 'Active clients';

  List<WellnessClientItem> get filteredClients => _clients;

  String get _tabParam =>
      _selectedTab == WellnessClientsTab.all ? 'ALL' : 'ACTIVE';

  WellnessClientItem _mapItem(WellnessClientApiItem item) {
    return WellnessClientItem(
      id: item.id,
      name: item.name,
      initials: item.initials,
      programmeName: item.subtitle,
      statusCaption: item.activityText,
      isActiveClient: item.isActive,
    );
  }

  Future<void> fetchClients({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      notifyListeners();
    }

    try {
      await _repository.getClients(
        tab: _tabParam,
        query: _searchQuery.trim(),
        onSuccess: (response) {
          _allCount = response.counts.all;
          _activeCount = response.counts.active;
          _clients = response.results.map(_mapItem).toList();
        },
        onError: (error) {
          if (!silent) {
            showToast(
              error.message.isNotEmpty
                  ? error.message
                  : 'Unable to load clients.',
              isError: true,
            );
          }
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setTab(WellnessClientsTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
    fetchClients();
  }

  void onSearchChanged(String value) {
    _searchQuery = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      fetchClients();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }
}
