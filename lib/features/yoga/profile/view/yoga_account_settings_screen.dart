import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/yoga/profile/view_model/yoga_account_settings_view_model.dart';
import 'package:zemyora_doctor/widgets/app_custom_text_field.dart';
import 'package:zemyora_doctor/widgets/create_profile_widgets.dart';

class YogaAccountSettingsScreen extends StatefulWidget {
  static const routeName = '/YogaAccountSettingsScreen';

  const YogaAccountSettingsScreen({super.key});

  @override
  State<YogaAccountSettingsScreen> createState() =>
      _YogaAccountSettingsScreenState();
}

class _YogaAccountSettingsScreenState extends State<YogaAccountSettingsScreen> {
  late final YogaAccountSettingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaAccountSettingsViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchPreferences();
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              child: Text(
                'App language',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2421),
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: YogaAccountSettingsViewModel.languageOptions.length,
                itemBuilder: (ctx, index) {
                  final lang =
                      YogaAccountSettingsViewModel.languageOptions[index];
                  final isSelected = lang == _viewModel.selectedLanguage;
                  return ListTile(
                    title: Text(
                      lang,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: const Color(0xFF1E2421),
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Color(0xFF395644),
                          )
                        : null,
                    onTap: () {
                      _viewModel.setLanguage(lang);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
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
                child: Consumer<YogaAccountSettingsViewModel>(
                  builder: (context, viewModel, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 25.h),
                                // Header row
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
                                            'Account settings',
                                            style: TextStyle(
                                              fontSize: 21.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            'Manage your preferences',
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
                                SizedBox(height: 18.h),

                                // App language
                                CustomTextField(
                                  key: ValueKey(
                                      'yas_lang_${viewModel.selectedLanguage}'),
                                  padding: EdgeInsets.zero,
                                  label: 'App language',
                                  initialValue: viewModel.selectedLanguage,
                                  readOnly: true,
                                  borderRadius: 14.r,
                                  onClick: () => _showLanguagePicker(context),
                                  onSuffixTap: () =>
                                      _showLanguagePicker(context),
                                  suffixWidget: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19.sp,
                                    color: const Color(0xFF5D6660),
                                  ),
                                ),
                                SizedBox(height: 20.h),

                                Text(
                                  'Notifications',
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                  ),
                                ),
                                SizedBox(height: 10.h),

                                _NotificationSwitchCard(
                                  title: 'Class reminders',
                                  subtitle: 'Before scheduled sessions',
                                  value: viewModel.classReminders,
                                  onChanged: viewModel.setClassReminders,
                                ),
                                SizedBox(height: 10.h),
                                _NotificationSwitchCard(
                                  title: 'New bookings',
                                  subtitle: 'When a patient books',
                                  value: viewModel.newBookings,
                                  onChanged: viewModel.setNewBookings,
                                ),
                                SizedBox(height: 10.h),
                                _NotificationSwitchCard(
                                  title: 'Library updates',
                                  subtitle: 'Recording approval status',
                                  value: viewModel.libraryUpdates,
                                  onChanged: viewModel.setLibraryUpdates,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Sticky bottom Save preferences CTA
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
                          child: ZemyoraPrimaryButton(
                            text: 'Save preferences',
                            isLoading: viewModel.isLoading,
                            onPressed: () =>
                                viewModel.savePreferences(context),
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

class _NotificationSwitchCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationSwitchCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE5EAE4), width: 1),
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
                    fontSize: 11.5.sp,
                    color: const Color(0xFF7B837E),
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: const Color(0xFF395644),
            activeThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFD9E0D7),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
