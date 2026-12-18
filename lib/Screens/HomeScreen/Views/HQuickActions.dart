import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/HomeScreen/Controller/HomeController.dart';
import 'package:mommilk_user/Screens/TimeLineScreen/ActivityTimeLineScreen.dart';
import 'package:mommilk_user/theme/app_theme.dart';

class HQuickActions extends StatelessWidget {
  HQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<Homecontroller>(
      builder:
          (controller) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Row(
              //children: [
              //   Text(
              //   'Quick Actions'.tr,
              // style: Theme.of(context).textTheme.headlineSmall,
              // ),
              // Spacer(),
              // Icon(
              // Icons.visibility,
              // size: 15.sp,
              // color: Color(0xffF43F5E),
              //),
              // TextButton(
              // onPressed: () {
              //   Get.to(
              // () => Activitytimelinescreen(),
              //   transition: Transition.rightToLeft,
              //);
              // },
              // child: Text(
              // "View Baby Activity".tr,
              // style: TextStyle(decoration: TextDecoration.underline, color: Color(0xff6A7282)),
              //),
              //),
              ///],
              //),
              SizedBox(height: 16.h),

              if (controller.selectedBady == null)
                Container()
              else
                Column(
                  children: [
                    _buildFeedingCard(context),
                    SizedBox(height: 12.h),
                    _buildDiaperCard(context),
                    SizedBox(height: 12.h),
                    _buildSleepCard(context),
                  ],
                ),
            ],
          ),
    );
  }

  Widget _buildFeedingCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          colors: [
            Colors.green.withOpacity(0.05),
            Colors.green.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.green.withOpacity(0.2), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: FaIcon(
                      FontAwesomeIcons.personBreastfeeding,
                      color: Colors.green,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Feeding'.tr,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Track breast or bottle feeding'.tr,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(
                            color: Theme.of(
                              context,
                            ).textTheme.bodySmall?.color?.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).disabledColor,
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48.h,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Homecontroller controller = Get.put(Homecontroller());
                          controller.showFeedingLogBottomSheet();
                        },
                        icon: Icon(Icons.play_arrow, size: 20.sp),
                        label: Text('Log Feeding'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Expanded(
                  //   child: SizedBox(
                  //     height: 48.h,
                  //     child: OutlinedButton.icon(
                  //       onPressed: () {},
                  //       icon: Icon(Icons.edit, size: 20.sp),
                  //       label: Text('Manual'),
                  //       style: OutlinedButton.styleFrom(
                  //         side: BorderSide(color: Colors.green),
                  //         foregroundColor: Colors.green,
                  //         shape: RoundedRectangleBorder(
                  //           borderRadius: BorderRadius.circular(12.r),
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDiaperCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          colors: [
            Colors.blue.withOpacity(0.05),
            Colors.blue.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.blue.withOpacity(0.2), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.baby_changing_station,
                      color: Colors.blue,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Diaper'.tr,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Track wet, soiled, or both'.tr,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(
                            color: Theme.of(
                              context,
                            ).textTheme.bodySmall?.color?.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Icon(
                  //   Icons.chevron_right,
                  //   color: Theme.of(context).disabledColor,
                  // ),
                ],
              ),
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: GetBuilder<Homecontroller>(
                  builder:
                      (controller) => ElevatedButton.icon(
                        onPressed: () {
                          controller.showDiaperChangeBottomSheet();
                        },
                        icon: Icon(Icons.add, size: 20.sp),
                        label: Text('Log Diaper Change'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSleepCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          colors: [
            Colors.purple.withOpacity(0.05),
            Colors.purple.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.purple.withOpacity(0.2), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(Icons.bedtime, color: Colors.purple, size: 24.sp),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sleep'.tr,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Track baby\'s sleep patterns'.tr,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(
                            color: Theme.of(
                              context,
                            ).textTheme.bodySmall?.color?.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).disabledColor,
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: GetBuilder<Homecontroller>(
                  builder:
                      (controller) => ElevatedButton.icon(
                        onPressed: () {
                          controller.showSleepLogBottomSheet();
                        },
                        icon: Icon(Icons.bedtime_outlined, size: 20.sp),
                        label: Text('Log Sleep'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
