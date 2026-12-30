import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/list_notifier.dart';
import 'package:get/state_manager.dart';
import 'package:intl/intl.dart';
import 'package:mommilk_user/Screens/AuthenticationScreen/Controller/AuthController.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Controller/ChatController.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Models/ChatModel.dart';
import 'package:mommilk_user/Screens/ChatScreen/Widget/MessageCard.dart';
import 'package:mommilk_user/Screens/ChatScreen/Widget/MessageTitleCard.dart';
import 'package:mommilk_user/Screens/ChatScreen/Widget/MessageTypeCard.dart';
import 'package:mommilk_user/Screens/HomeScreen/Controller/HomeController.dart';

class ChatScreen extends StatefulWidget {
  ChatScreen({super.key});

  /// The route of the chat on screen, or null when no chat is open.
  static Route<dynamic>? openRoute;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  Chatcontroller ctrl = Get.find();
  Route<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    ChatScreen.openRoute = _route;
    // Runs when the chat first shows and again when it is uncovered.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ctrl.markAllAsRead();
    });
  }

  @override
  void dispose() {
    // A newer chat screen may already own the controller.
    if (ChatScreen.openRoute == _route) {
      ChatScreen.openRoute = null;
      ctrl.currentUser = -1;
      ctrl.currentUserName = "";
      ctrl.sessionID = -1;
    }
    // ✅ FIX ISSUE 3: REMOVED Get.back() from dispose()
    // Get.back() here was popping the stack a second time,
    // causing the app to skip Find Buyers and go straight to Connections.
    // The back button on the AppBar (in MessageTitleCard) already handles navigation.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: GetBuilder<Chatcontroller>(
          builder: (__) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFEF0F0), Color(0xFFFEFAFA)],
                    ),
                  ),
                  child: SafeArea(bottom: false, child: MessageTitleCard()),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    reverse: true,
                    controller: __.scrollController,
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: 16.h),
                        ..._messages(__.messageList),
                        SizedBox(height: 22.h),
                      ],
                    ),
                  ),
                ),
                SafeArea(top: false, child: MessageTypeCard()),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The bubbles, with a date line above the first message of each day.
  List<Widget> _messages(List<ChatMessage> messages) {
    final widgets = <Widget>[];
    DateTime? day;

    for (final data in messages) {
      final time = data.createdAt.toLocal();
      final date = DateUtils.dateOnly(time);

      if (date != day) {
        if (day != null) widgets.add(SizedBox(height: 16.h));
        widgets.add(_dateLine(date));
        widgets.add(SizedBox(height: 16.h));
        day = date;
      } else {
        widgets.add(SizedBox(height: 10.h));
      }

      widgets.add(
        MessageCard(
          isRead: data.isRead || data.readAt != null,
          isDelivered: data.isDelivered || data.deliveredAt != null,
          isSented: data.senderId == user.id,
          message: data.content,
          messageTime: time.toString(),
        ),
      );
    }

    return widgets;
  }

  Widget _dateLine(DateTime date) {
    final line = Container(width: 34.w, height: 1, color: Color(0xFFB9B5B6));

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        line,
        SizedBox(width: 14.w),
        Text(
          DateFormat("dd MMM yyyy").format(date),
          style: TextStyle(
            fontSize: 11.5.sp,
            height: 1.3,
            letterSpacing: 0,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6A6667),
          ),
        ),
        SizedBox(width: 14.w),
        line,
      ],
    );
  }
}
