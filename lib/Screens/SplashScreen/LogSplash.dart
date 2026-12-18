// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get_core/src/get_main.dart';
// import 'package:get/get_navigation/src/extension_navigation.dart';
// import 'package:mommilk_user/Screens/AuthenticationScreen/AuthenticationScreen.dart';
// import 'package:mommilk_user/Screens/SplashScreen/SplashScreen2.dart';

// class SplashScreen extends StatelessWidget {
//   SplashScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Color(0xFFFFF6F3),
//       body: SafeArea(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             /// Skip
//             Align(
//               alignment: Alignment.topRight,
//               child: Padding(
//                 padding: EdgeInsets.only(right: 16.w),
//                 child: TextButton(
//                   onPressed: () {
//                     // Navigate to Authentication Screen using GetX
//                     Get.offAll(() => SplashScreen2());
//                   },
//                   child: Text(
//                     "Skip".tr,
//                     style: TextStyle(color: Colors.black),
//                   ),
//                 ),
//               ),
//             ),

//             /// Phone Mock Image (FIXED)
//             Container(
//               width: 230.w,
//               height: 435.h, // 🔽 reduced height
//               child: Image.asset("lib/Assets/logsplash.png", fit: BoxFit.cover),
//             ),

//             SizedBox(height: 30.h), // 🔽 reduced spacing
//             /// Pills
//             Container(
//               width: 220.w,
//               height: 35.h,
//               child: ListView(
//                 scrollDirection: Axis.horizontal,
//                 padding: EdgeInsets.symmetric(horizontal: 10.w),
//                 children: [
//                   _Pill(icon: Icons.add, label: "Log", active: true),
//                   SizedBox(width: 12.w),
//                   _Pill(icon: Icons.receipt_long, label: "Report"),
//                   SizedBox(width: 12.w),
//                   _Pill(icon: Icons.favorite_border, label: "Connect"),
//                 ],
//               ),
//             ),

//             SizedBox(height: 22.h),

//             /// Title
//             Text(
//               "Nourishing Every Baby".tr,
//               style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w700),
//             ),

//             SizedBox(height: 10.h),

//             /// Subtitle
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 30.w),
//               child: Text(
//                 "A caring platform designed to support babies with safe milk sharing and daily care tracking.".tr,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 15.sp, color: Colors.black54),
//               ),
//             ),

//             SizedBox(height: 10.h),

//             /// Dots Indicator (STATIC)
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [_dot(active: true), _dot(), _dot()],
//             ),

//             SizedBox(height: 15.h),

//             /// Get Started Button (UI ONLY)
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 30.w),
//               child: SizedBox(
//                 height: 56.h,
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     Get.offAll(() => Authenticationscreen());
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.black,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(30.r),
//                     ),
//                   ),
//                   child: Text(
//                     "Get Started".tr,
//                     style: TextStyle(fontSize: 16.sp, color: Colors.white),
//                   ),
//                 ),
//               ),
//             ),

//             SizedBox(height: 20.h),
//           ],
//         ),
//       ),
//     );
//   }
// }

// /// Individual Pill Widget
// class _Pill extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final bool active;

//   _Pill({required this.icon, required this.label, this.active = false});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 9.h),
//       decoration: BoxDecoration(
//         color:
//             active ? Color(0xFFFF6B6B).withOpacity(0.15) : Colors.white,
//         borderRadius: BorderRadius.circular(26.r),
//       ),
//       child: Row(
//         children: [
//           Icon(
//             icon,
//             size: 20.sp,
//             color: active ? Color(0xFFFF6B6B) : Colors.grey,
//           ),
//           SizedBox(width: 6.w),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 13.sp,
//               fontWeight: FontWeight.w500,
//               color: active ? Color(0xFFFF6B6B) : Colors.grey,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// /// Dot Widget
// Widget _dot({bool active = false}) {
//   return Container(
//     margin: EdgeInsets.symmetric(horizontal: 4.w),
//     width: active ? 22 : 8,
//     height: 8.h,
//     decoration: BoxDecoration(
//       color: active ? Color(0xFFFF6B6B) : Colors.grey.shade300,
//       borderRadius: BorderRadius.circular(10.r),
//     ),
//   );
// }
