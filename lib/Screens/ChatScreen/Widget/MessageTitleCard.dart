import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Controller/ChatController.dart';

class MessageTitleCard extends StatelessWidget {
  MessageTitleCard({super.key});
  final Chatcontroller ctrl = Get.find();

  @override
  Widget build(BuildContext context) {
    final name = ctrl.currentUserName.trim();
    final two = name.characters.take(2).toString();
    final initials = two.isEmpty ? "" : two[0].toUpperCase() + two.substring(1);

    return Container(
      height: 69.h,
      padding: EdgeInsets.fromLTRB(15.w, 8.h, 15.w, 14.h),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE8E4E4))),
      ),
      child: Row(
        children: [
          Container(
            width: 34.r,
            height: 34.r,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  ctrl.currentUser = -1;
                  ctrl.currentUserName = "";
                  Get.back();
                },
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: Colors.black,
                  size: 27.r,
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Container(
            width: 45.r,
            height: 45.r,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFFBC6B3),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              initials,
              style: TextStyle(
                fontSize: 17.sp,
                letterSpacing: 0,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFD9482B),
              ),
            ),
          ),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  ctrl.currentUserName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17.5.sp,
                    height: 1.2,
                    letterSpacing: 0,
                    color: const Color(0xFF111111),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  (ctrl.isDonar) ? "Milk Donar".tr : "Milk Recipient".tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 13.3.sp,
                    height: 1.2,
                    letterSpacing: 0,
                    color: const Color(0xFF4F4B4C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
