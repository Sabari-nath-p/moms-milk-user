import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Controller/ChatController.dart';

class MessageTypeCard extends StatelessWidget {
  MessageTypeCard({super.key});

  final Chatcontroller ctrl = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(15.w, 11.h, 15.w, 7.h),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE8E4E4))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 6.h),
              constraints: BoxConstraints(minHeight: 44.h, maxHeight: 110.h),
              decoration: BoxDecoration(
                color: const Color(0xFFF2EEEE),
                borderRadius: BorderRadius.circular(22.r),
              ),
              // Centres one line, and grows with the text up to the limit.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: TextField(
                      controller: ctrl.messageText,
                      textAlignVertical: TextAlignVertical.center,
                      minLines: 1,
                      maxLines: null,
                      style: TextStyle(
                        fontSize: 14.sp,
                        letterSpacing: 0,
                        color: Colors.black,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                        hintStyle: TextStyle(
                          fontSize: 14.sp,
                          letterSpacing: 0,
                          color: const Color(0xFF5F5B5C),
                        ),
                        hintText: "Type a message".tr,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 11.w),
          // The Message tab's icon. It is a filled circle with the plane cut
          // out, so it is the button itself.
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              if (ctrl.messageText.text.isNotEmpty) {
                ctrl.sentMessage(ctrl.messageText.text);
                ctrl.messageText.text = "";
              }
            },
            child: SizedBox(
              width: 44.r,
              height: 44.r,
              child: Center(
                child: FaIcon(
                  FontAwesomeIcons.telegram,
                  color: const Color(0xFFF6523A),
                  size: 43.r,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
