import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Controller/ChatController.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Models/SessionModel.dart';

class ChatListCard extends StatelessWidget {
  final ChatSession session;
  final bool showDivider;
  const ChatListCard({
    super.key,
    required this.session,
    this.showDivider = true,
  });

  static const _pastels = [
    Color(0xFFFFD3C5),
    Color(0xFFFFD2D2),
    Color(0xFFFFD6BD),
  ];

  @override
  Widget build(BuildContext context) {
    final name = session.otherUser!.name;
    final unread = session.unreadCount != 0;

    return InkWell(
      onTap: () {
        Chatcontroller ctrl = Get.find();
        ctrl.OpenChatUser(
          userID: session.otherUser!.id,
          isDonar: session.otherUser!.userType != "BUYER",
          session: session.id,
          userName: name,
        );
      },
      child: Container(
        constraints: BoxConstraints(minHeight: 68.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: _avatar(name)),
              SizedBox(width: 12.w),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: showDivider
                        ? const Border(
                            bottom: BorderSide(color: Color(0xFFE2E0E0)),
                          )
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.sp,
                                letterSpacing: 0,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0B0B0B),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            (session.lastMessageAt == null)
                                ? ""
                                : DateFormat(
                                    "hh:mm a",
                                  ).format(session.lastMessageAt!.toLocal()),
                            style: TextStyle(
                              fontSize: 13.sp,
                              letterSpacing: 0,
                              color: unread
                                  ? Colors.black
                                  : const Color(0xFF5F5B5C),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      // The line is kept when there is no message, so every
                      // name sits at the same height.
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              session.lastMessage?.content ?? "",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                letterSpacing: 0,
                                height: 1.25,
                                fontWeight: unread
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: unread
                                    ? Colors.black
                                    : const Color(0xFF4F4B4C),
                              ),
                            ),
                          ),
                          if (unread) ...[
                            SizedBox(width: 8.w),
                            Container(
                              height: 17.h,
                              constraints: BoxConstraints(minWidth: 17.h),
                              padding: EdgeInsets.symmetric(horizontal: 5.w),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(9.r),
                              ),
                              child: Text(
                                session.unreadCount.toString(),
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  height: 1,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Names that are phone numbers get two digits in white on coral; other
  /// names get their first letter in brown on a pastel circle.
  Widget _avatar(String name) {
    final trimmed = name.trim();
    final isNumber = RegExp(r'^\+?\d').hasMatch(trimmed);
    final initials = trimmed.characters
        .take(isNumber ? 2 : 1)
        .toString()
        .toUpperCase();

    return Container(
      width: 45.r,
      height: 45.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isNumber
            ? const Color(0xFFFA9A7F)
            : _pastels[session.id % _pastels.length],
      ),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: isNumber ? 21.sp : 22.sp,
          fontWeight: FontWeight.w500,
          color: isNumber ? Colors.white : const Color(0xFFA23A1B),
        ),
      ),
    );
  }
}
