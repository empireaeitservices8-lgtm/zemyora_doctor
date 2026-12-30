import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora_doctor/features/wellness/clients/view/wellness_client_details_screen.dart';
import 'package:zemyora_doctor/features/wellness/clients/view_model/wellness_client_details_view_model.dart';
import 'package:zemyora_doctor/features/wellness/clients/view_model/wellness_clients_view_model.dart';

class WellnessClientsScreen extends StatefulWidget {
  final bool isActive;

  const WellnessClientsScreen({
    super.key,
    this.isActive = false,
  });

  @override
  State<WellnessClientsScreen> createState() => _WellnessClientsScreenState();
}

class _WellnessClientsScreenState extends State<WellnessClientsScreen> {
  late final WellnessClientsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessClientsViewModel();
    _viewModel.fetchClients();
  }

  @override
  void didUpdateWidget(covariant WellnessClientsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _viewModel.fetchClients(silent: true);
    }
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
        child: SafeArea(
          bottom: false,
          child: Consumer<WellnessClientsViewModel>(
            builder: (context, viewModel, _) {
              final clients = viewModel.filteredClients;
              return RefreshIndicator(
                color: const Color(0xFF395644),
                onRefresh: () => viewModel.fetchClients(silent: true),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 110.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Clients',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        'Your coaching clients',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: const Color(0xFF6B736E),
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Search clients field
                      Container(
                        height: 46.h,
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: const Color(0xFFE5EAE4),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 20.sp,
                              color: const Color(0xFF5D6660),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: TextField(
                                controller: viewModel.searchController,
                                onChanged: viewModel.onSearchChanged,
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  color: const Color(0xFF1E2421),
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Search clients',
                                  hintStyle: TextStyle(
                                    fontSize: 13.sp,
                                    color: const Color(0xFF8C948F),
                                  ),
                                  filled: false,
                                  fillColor: Colors.transparent,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),

                      // All clients / Active clients tabs
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDF2E8),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          children: [
                            _ClientTabPill(
                              label: 'All clients (${viewModel.allCount})',
                              isSelected: viewModel.selectedTab ==
                                  WellnessClientsTab.all,
                              onTap: () =>
                                  viewModel.setTab(WellnessClientsTab.all),
                            ),
                            _ClientTabPill(
                              label:
                                  'Active clients (${viewModel.activeCount})',
                              isSelected: viewModel.selectedTab ==
                                  WellnessClientsTab.active,
                              onTap: () =>
                                  viewModel.setTab(WellnessClientsTab.active),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18.h),

                      // Section heading
                      Text(
                        viewModel.sectionTitle,
                        style: TextStyle(
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E2421),
                        ),
                      ),
                      SizedBox(height: 12.h),

                      if (clients.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 28.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: const Color(0xFFE5EAE4),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'No clients found.',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: const Color(0xFF6B736E),
                              ),
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: clients.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (_, index) {
                            final client = clients[index];
                            return GestureDetector(
                              onTap: () => Navigator.pushNamed(
                                context,
                                WellnessClientDetailsScreen.routeName,
                                arguments: WellnessClientDetailsParams(
                                  id: client.id,
                                  name: client.name,
                                  assignedPlan: client.programmeName,
                                ),
                              ),
                              child: Container(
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
                                    Container(
                                      width: 48.w,
                                      height: 48.w,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8F0E4),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Text(
                                        client.initials,
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF395644),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            client.name,
                                            style: TextStyle(
                                              fontSize: 14.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            client.programmeName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              color: const Color(0xFF7B837E),
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            client.statusCaption,
                                            style: TextStyle(
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w700,
                                              color: client.isActiveClient
                                                  ? const Color(0xFF284233)
                                                  : const Color(0xFF6B736E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ClientTabPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ClientTabPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 36.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? const Color(0xFF1E2421)
                  : const Color(0xFF6B736E),
            ),
          ),
        ),
      ),
    );
  }
}
