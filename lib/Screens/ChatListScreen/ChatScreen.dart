import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:get/instance_manager.dart';
import 'package:get/state_manager.dart';
import 'package:mommilk_user/Screens/AuthenticationScreen/Controller/AuthController.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Controller/ChatController.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Views/ChatListCard.dart';
import 'package:mommilk_user/Screens/Dashboard/Controller/DashboardController.dart';
import 'package:mommilk_user/Screens/HomeScreen/Controller/HomeController.dart';
import 'package:mommilk_user/theme/app_theme.dart';

class ChatListScreen extends StatefulWidget {
  ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  String _query = "";

  @override
  Widget build(BuildContext context) {
    return GetBuilder<Chatcontroller>(
      builder: (__) {
        final query = _query.trim().toLowerCase();
        final sessions = __.chatSessionList
            .where(
              (s) => (s.otherUser?.name ?? "").toLowerCase().contains(query),
            )
            .toList();

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFDEFEE), Colors.white],
                stops: [0.0, 0.22],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 0),
                    child: Text(
                      "My Connections".tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20.sp,
                        letterSpacing: 0,
                        height: 1,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0B0B0B),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  _searchField(),
                  SizedBox(height: 7.h),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(top: 7.h, bottom: 12.h),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        children: [
                          if (__.chatSessionList.isEmpty)
                            Container(
                              height: MediaQuery.of(context).size.height - 300,
                              width: double.infinity,
                              alignment: Alignment.center,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    "lib/Assets/AppIcon.png",
                                    width: 80.w,
                                  ),
                                  SizedBox(height: 20.h),
                                  (user.userType == "DONOR")
                                      ? Text(
                                          "No buyer connected yet".tr,
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        )
                                      : Text(
                                          "Not connected with\nany donor".tr,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),

                                  if (user.userType != "DONOR")
                                    Container(
                                      width: 200.w,
                                      margin: EdgeInsets.only(top: 20.h),
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.roundButtonGradient,
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                      ),
                                      child: ElevatedButton(
                                        onPressed: () {
                                          DashboardController controller =
                                              Get.put(DashboardController());
                                          controller.selectedMenu = 2;
                                          controller.update();
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors
                                              .transparent, // remove default background
                                          shadowColor: Colors
                                              .transparent, // remove shadow
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.search,
                                              size: 20.sp,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 8.w),
                                            Text(
                                              "Find Donors".tr,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          for (var i = 0; i < sessions.length; i++)
                            ChatListCard(
                              session: sessions[i],
                              showDivider: i != sessions.length - 1,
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
      },
    );
  }

  Widget _searchField() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: Color(0xFFE4E1E2)),
    );

    return Container(
      height: 37.h,
      margin: EdgeInsets.symmetric(horizontal: 14.w),
      child: TextField(
        onChanged: (value) => setState(() => _query = value),
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        expands: true,
        maxLines: null,
        textAlignVertical: TextAlignVertical.center,
        textInputAction: TextInputAction.search,
        style: TextStyle(
          fontSize: 15.sp,
          letterSpacing: 0,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          hintText: "Search connections".tr,
          hintStyle: TextStyle(
            fontSize: 15.sp,
            letterSpacing: 0,
            color: const Color(0xFF5F5B5C),
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: 14.w, right: 10.w),
            child: Icon(
              Icons.search,
              size: 23.r,
              color: const Color(0xFF3A3738),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(),
          enabledBorder: border,
          focusedBorder: border,
        ),
      ),
    );
  }
}
