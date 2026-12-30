import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/doctor/profile/view_model/notification_preferences_view_model.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  static const routeName = '/NotificationPreferencesScreen';

  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  late final NotificationPreferencesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = NotificationPreferencesViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFFF7F7F1),
          body: Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(-0.85, -1.0),
                      radius: 1.05,
                      colors: [
                        Color(0xFFD5E5CB),
                        Color(0x99E6F0DF),
                        Color(0x00F7F7F1),
                      ],
                      stops: [0.0, 0.48, 1.0],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Consumer<NotificationPreferencesViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),
                                if (viewModel.isLoadingPrefs)
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 12.h),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4.r),
                                      child: const LinearProgressIndicator(
                                        minHeight: 3,
                                        backgroundColor: Color(0xFFDCE5D8),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Color(0xFF395644),
                                        ),
                                      ),
                                    ),
                                  ),
                                // Header
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      behavior: HitTestBehavior.opaque,
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          top: 2.h,
                                          right: 12.w,
                                          bottom: 6.h,
                                        ),
                                        child: Icon(
                                          Icons.chevron_left_rounded,
                                          size: 26.sp,
                                          color: const Color(0xFF283C30),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Notifications',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Choose which updates you receive',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: const Color(0xFF6B736E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20.h),

                                const _PrefSectionTitle('Consultations'),
                                _PrefToggleCard(
                                  title: 'New booking requests',
                                  subtitle:
                                      'When a patient requests an appointment',
                                  value: viewModel.newBookingRequests,
                                  onChanged: viewModel.setNewBookingRequests,
                                ),
                                SizedBox(height: 10.h),
                                _PrefToggleCard(
                                  title: 'Appointment reminders',
                                  subtitle: 'Before a scheduled consultation',
                                  value: viewModel.appointmentReminders,
                                  onChanged: viewModel.setAppointmentReminders,
                                ),
                                SizedBox(height: 10.h),
                                _PrefToggleCard(
                                  title: 'Booking changes',
                                  subtitle:
                                      'Reschedule, confirmation and cancellation',
                                  value: viewModel.bookingChanges,
                                  onChanged: viewModel.setBookingChanges,
                                ),
                                SizedBox(height: 20.h),

                                const _PrefSectionTitle('Practice updates'),
                                _PrefToggleCard(
                                  title: 'Follow-up reminders',
                                  subtitle: 'When a follow-up is due',
                                  value: viewModel.followUpReminders,
                                  onChanged: viewModel.setFollowUpReminders,
                                ),
                                SizedBox(height: 10.h),
                                _PrefToggleCard(
                                  title: 'Pending care documents',
                                  subtitle:
                                      'Unsigned prescriptions and treatment plans',
                                  value: viewModel.pendingCareDocuments,
                                  onChanged: viewModel.setPendingCareDocuments,
                                ),
                                SizedBox(height: 10.h),
                                _PrefToggleCard(
                                  title: 'Product updates',
                                  subtitle:
                                      'Optional app news and announcements',
                                  value: viewModel.productUpdates,
                                  onChanged: viewModel.setProductUpdates,
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Save preferences button
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Save preferences',
                            isLoading: viewModel.isLoading,
                            onPressed: () => viewModel.savePreferences(context),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrefSectionTitle extends StatelessWidget {
  final String text;

  const _PrefSectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF4F5A53),
        ),
      ),
    );
  }
}

class _PrefToggleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PrefToggleCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFE5EAE4),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E2421),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: const Color(0xFF7B837E),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          GestureDetector(
            onTap: () => onChanged(!value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 44.w,
              height: 26.h,
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                color: value
                    ? const Color(0xFF395644)
                    : const Color(0xFFD5DDD3),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 180),
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 20.w,
                  height: 20.w,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
