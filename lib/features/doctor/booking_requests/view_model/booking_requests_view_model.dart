import 'package:zemyora_doctor/features/doctor/booking_requests/model/booking_request_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class BookingRequestsViewModel extends ViewModel {
  BookingRequestStatus _selectedTab = BookingRequestStatus.pending;

  final List<BookingRequestModel> _allRequests = const [];

  BookingRequestStatus get selectedTab => _selectedTab;

  int get pendingCount => _allRequests
      .where((r) => r.status == BookingRequestStatus.pending)
      .length;

  List<BookingRequestModel> get filteredRequests =>
      _allRequests.where((r) => r.status == _selectedTab).toList();

  void setTab(BookingRequestStatus tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }
}
