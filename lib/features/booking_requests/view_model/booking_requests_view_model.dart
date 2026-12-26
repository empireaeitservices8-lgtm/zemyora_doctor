import 'package:zemyora_doctor/features/booking_requests/model/booking_request_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

class BookingRequestsViewModel extends ViewModel {
  BookingRequestStatus _selectedTab = BookingRequestStatus.pending;

  final List<BookingRequestModel> _allRequests = const [
    BookingRequestModel(
      requestId: 'ZM-R1042',
      patientName: 'Nisha Thomas',
      age: 28,
      gender: 'Female',
      country: 'India',
      mode: 'Video',
      visitType: 'Initial',
      shortDate: '26 Dec, Sat',
      fullDate: '26 Dec 2026 • Saturday',
      requestedTime: '10:30 AM',
      requestedRange: '10:30–11:00 AM IST',
      reasonForVisit: 'Initial Ayurveda consultation',
      status: BookingRequestStatus.pending,
    ),
    BookingRequestModel(
      requestId: 'ZM-R1043',
      patientName: 'Anjali Pillai',
      age: 34,
      gender: 'Female',
      country: 'India',
      mode: 'Video',
      visitType: 'Follow-up',
      shortDate: '26 Dec, Sat',
      fullDate: '26 Dec 2026 • Saturday',
      requestedTime: '11:00 AM',
      requestedRange: '11:00–11:30 AM IST',
      reasonForVisit: 'Follow-up on herbal prescription',
      status: BookingRequestStatus.pending,
    ),
    BookingRequestModel(
      requestId: 'ZM-R1044',
      patientName: 'Rahul Menon',
      age: 41,
      gender: 'Male',
      country: 'UAE',
      mode: 'Audio',
      visitType: 'Initial',
      shortDate: '26 Dec, Sat',
      fullDate: '26 Dec 2026 • Saturday',
      requestedTime: '02:00 PM',
      requestedRange: '02:00–02:30 PM IST',
      reasonForVisit: 'Digestive wellness & lifestyle guidance',
      status: BookingRequestStatus.pending,
    ),
    BookingRequestModel(
      requestId: 'ZM-R1038',
      patientName: 'Priya Das',
      age: 29,
      gender: 'Female',
      country: 'India',
      mode: 'Video',
      visitType: 'Follow-up',
      shortDate: '25 Dec, Fri',
      fullDate: '25 Dec 2026 • Friday',
      requestedTime: '03:30 PM',
      requestedRange: '03:30–04:00 PM IST',
      reasonForVisit: 'Panchakarma follow-up review',
      status: BookingRequestStatus.confirmed,
    ),
    BookingRequestModel(
      requestId: 'ZM-R1031',
      patientName: 'Sanjay Rao',
      age: 45,
      gender: 'Male',
      country: 'India',
      mode: 'Audio',
      visitType: 'Initial',
      shortDate: '24 Dec, Thu',
      fullDate: '24 Dec 2026 • Thursday',
      requestedTime: '09:00 AM',
      requestedRange: '09:00–09:30 AM IST',
      reasonForVisit: 'General consultation',
      status: BookingRequestStatus.declined,
    ),
  ];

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
