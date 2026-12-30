import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/notifications/model/notification_model.dart';
import 'package:zemyora_doctor/features/doctor/notifications/repository/notifications_repository.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class NotificationCategoryParams {
  final String category;
  final String title;
  final List<NotificationItemModel> initialItems;

  const NotificationCategoryParams({
    required this.category,
    required this.title,
    this.initialItems = const [],
  });
}

class NotificationCategoryScreen extends StatefulWidget {
  static const routeName = '/NotificationCategoryScreen';

  final NotificationCategoryParams params;

  const NotificationCategoryScreen({
    super.key,
    required this.params,
  });

  @override
  State<NotificationCategoryScreen> createState() =>
      _NotificationCategoryScreenState();
}

class _NotificationCategoryScreenState
    extends State<NotificationCategoryScreen> {
  final NotificationsRepository _repository = NotificationsRepository();
  late List<NotificationItemModel> _items;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _items = List<NotificationItemModel>.from(widget.params.initialItems);
  }

  Future<void> _refresh() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await _repository.getNotifications(
        onSuccess: (response) {
          _items = response.results
              .where(
                (n) =>
                    n.category.toLowerCase() ==
                    widget.params.category.toLowerCase(),
              )
              .toList();
        },
      );
    } catch (_) {
      // Handled by repository
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _markAsRead(int index) async {
    if (index < 0 || index >= _items.length) return;
    final item = _items[index];
    if (item.isRead) return;

    setState(() {
      _items[index] = item.copyWith(isRead: true);
    });

    final id = item.apiId;
    if (id == null) return;

    try {
      await _repository.markAsRead(
        notificationId: id,
        onSuccess: (response) {
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() {
              _items[index] = item;
            });
          }
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to mark notification as read.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    }
  }

  String _formatCreatedAt(String iso) {
    if (iso.isEmpty) return '';
    final parsed = DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return '';
    return DateFormat('d MMM • hh:mm a').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final countText = _items.length == 1
        ? '1 notification'
        : '${_items.length} notifications';

    return AnnotatedRegion<SystemUiOverlayStyle>(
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
              child: RefreshIndicator(
                color: const Color(0xFF395644),
                onRefresh: _refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 30.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.params.title,
                                  style: TextStyle(
                                    fontSize: 21.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2421),
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  countText,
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

                      if (_items.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 44.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: const Color(0xFFE5EAE4),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                NotificationItemModel.iconForCategory(
                                  widget.params.category,
                                ),
                                size: 32.sp,
                                color: const Color(0xFF8C968F),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'No notifications in ${widget.params.title}',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF4F5A53),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (_, index) {
                            final item = _items[index];
                            final timeText = _formatCreatedAt(item.createdAt);
                            return GestureDetector(
                              onTap: () => _markAsRead(index),
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(14.w),
                                decoration: BoxDecoration(
                                  color: item.isRead
                                      ? Colors.white
                                      : const Color(0xFFF4F8F1),
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: item.isRead
                                        ? const Color(0xFFE5EAE4)
                                        : const Color(0xFF395644)
                                            .withValues(alpha: 0.25),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: 0.025),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: 42.w,
                                          height: 42.w,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEEF3EB),
                                            borderRadius:
                                                BorderRadius.circular(10.r),
                                          ),
                                          child: Icon(
                                            item.icon,
                                            size: 20.sp,
                                            color: const Color(0xFF395644),
                                          ),
                                        ),
                                        if (!item.isRead)
                                          Positioned(
                                            top: -2.h,
                                            right: -2.w,
                                            child: Container(
                                              width: 9.w,
                                              height: 9.w,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFB58E4E),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 1.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1E2421),
                                            ),
                                          ),
                                          SizedBox(height: 3.h),
                                          Text(
                                            item.subtitle,
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              color: const Color(0xFF7B837E),
                                            ),
                                          ),
                                          if (timeText.isNotEmpty) ...[
                                            SizedBox(height: 4.h),
                                            Text(
                                              timeText,
                                              style: TextStyle(
                                                fontSize: 10.sp,
                                                color: const Color(0xFF8C968F),
                                              ),
                                            ),
                                          ],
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
