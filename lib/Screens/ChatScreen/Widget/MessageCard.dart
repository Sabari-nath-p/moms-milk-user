import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class MessageCard extends StatelessWidget {
  // Chosen to stay distinct from each other on the red bubble.
  static const Color _unreadTick = Color(0xFFD9D9D9);
  static const Color _readTick = Color(0xFF0D47A1);

  final bool isSented;
  final bool isRead;
  final bool isDelivered;
  final String messageTime;
  final String message;
  const MessageCard({
    super.key,
    required this.isSented,
    required this.isRead,
    required this.isDelivered,
    required this.messageTime,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final round = Radius.circular(15.r);
    final metaColor = isSented ? Colors.white : const Color(0xFF5F5B5C);

    return Align(
      alignment: isSented ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.fromLTRB(14.w, 8.h, 12.w, 7.h),
        constraints: BoxConstraints(maxWidth: 280.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: round,
            topRight: round,
            bottomRight: round,
            bottomLeft: isSented ? round : Radius.circular(4.r),
          ),
          color: isSented ? const Color(0xFFF6523A) : const Color(0xFFF4F2F2),
        ),
        // The bubble is as wide as the longer of the message and the time.
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                message,
                style: TextStyle(
                  fontSize: 15.5.sp,
                  height: 1.2,
                  letterSpacing: 0,
                  color: isSented ? Colors.white : const Color(0xFF111111),
                ),
              ),
              Padding(
                // Keeps the time indented under short messages.
                padding: EdgeInsets.only(left: isSented ? 20.w : 45.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      DateFormat("hh:mm a").format(DateTime.parse(messageTime)),
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        height: 1.25,
                        letterSpacing: 0,
                        color: metaColor,
                      ),
                    ),
                    if (isSented) ...[
                      SizedBox(width: 4.w),
                      // One grey tick when sent, two once delivered, and two
                      // blue ones once read.
                      Icon(
                        isRead || isDelivered ? Icons.done_all : Icons.done,
                        color: isRead ? _readTick : _unreadTick,
                        size: 14.r,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
