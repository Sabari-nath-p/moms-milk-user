import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/OnboardingScreen/Controller/OnboardingController.dart';
import 'package:mommilk_user/Screens/OnboardingScreen/Views/CountryPickerSheet.dart';
import 'package:mommilk_user/Utils/Countries.dart';

class UserDetailsStep extends StatelessWidget {
  UserDetailsStep({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<Onboardingcontroller>(
      builder: (controller) {
        return SingleChildScrollView(
          padding: EdgeInsets.all(24.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personal Information'.tr,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Please provide your basic information to create your profile.'
                    .tr,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.black.withOpacity(.8),
                ),
              ),
              SizedBox(height: 32.h),

              // Name Field
              TextField(
                controller: controller.nameController,
                textInputAction: TextInputAction.next,
                style: TextStyle(fontSize: 16.sp),
                decoration: InputDecoration(
                  labelText: 'Full Name *'.tr,
                  hintText: 'Enter your full name'.tr,
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Colors.grey[400]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
              Obx(
                () => controller.nameError.value.isNotEmpty
                    ? Padding(
                        padding: EdgeInsets.only(top: 6.h, left: 4.w),
                        child: Text(
                          controller.nameError.value,
                          style: TextStyle(color: Colors.red, fontSize: 12.sp),
                        ),
                      )
                    : SizedBox.shrink(),
              ),

              SizedBox(height: 20.h),

              // Phone Number with Country Code
              Row(
                children: [
                  SizedBox(
                    width: 120.w,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12.r),
                      onTap: () => showCountryPicker(
                        context,
                        selectedIso: controller.selectedCountryIso,
                        onSelected: (c) {
                          controller.selectedCountryCode = c.dial;
                          controller.selectedCountryIso = c.iso;
                          controller.phoneError.value = '';
                          controller.zipError.value = '';
                          controller.update();
                        },
                      ),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Code'.tr,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 16.h,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide(color: Colors.grey[400]!),
                          ),
                        ),
                        child: Row(
                          children: [
                            if (controller.selectedCountryCode.isEmpty) ...[
                              Icon(Icons.flag_outlined, size: 20.sp),
                              SizedBox(width: 6.w),
                              Expanded(
                                child: Text(
                                  'Select'.tr,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                            ] else ...[
                              Text(
                                Country.byIso(
                                      controller.selectedCountryIso,
                                    )?.flag ??
                                    '',
                                style: TextStyle(fontSize: 20.sp),
                              ),
                              SizedBox(width: 6.w),
                              Expanded(
                                child: Text(
                                  controller.selectedCountryCode,
                                  style: TextStyle(fontSize: 15.sp),
                                ),
                              ),
                            ],
                            Icon(Icons.arrow_drop_down, size: 22.sp),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: TextField(
                      controller: controller.phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      style: TextStyle(fontSize: 16.sp),
                      maxLength:
                          Country.byIso(
                            controller.selectedCountryIso,
                          )?.phoneRule.max ??
                          15,
                      buildCounter:
                          (
                            context, {
                            required currentLength,
                            required isFocused,
                            required maxLength,
                          }) => null,
                      decoration: InputDecoration(
                        labelText: 'Phone Number *'.tr,
                        hintText:
                            Country.byIso(controller.selectedCountryIso) == null
                            ? 'Enter phone number'.tr
                            : Country.byIso(
                                controller.selectedCountryIso,
                              )!.phoneHint,
                        prefixIcon: Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Obx(
                () => controller.phoneError.value.isNotEmpty
                    ? Padding(
                        padding: EdgeInsets.only(top: 6.h, left: 4.w),
                        child: Text(
                          controller.phoneError.value,
                          style: TextStyle(color: Colors.red, fontSize: 12.sp),
                        ),
                      )
                    : SizedBox.shrink(),
              ),

              SizedBox(height: 20.h),

              // Zip Code
              TextField(
                controller: controller.zipCodeController,
                keyboardType:
                    (Country.byIso(
                          controller.selectedCountryIso,
                        )?.zipRule.numeric ??
                        false)
                    ? TextInputType.number
                    : TextInputType.text,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                style: TextStyle(fontSize: 16.sp),
                maxLength:
                    Country.byIso(
                      controller.selectedCountryIso,
                    )?.zipRule.maxLength ??
                    10,
                buildCounter:
                    (
                      context, {
                      required currentLength,
                      required isFocused,
                      required maxLength,
                    }) => null,
                decoration: InputDecoration(
                  labelText:
                      (Country.byIso(
                            controller.selectedCountryIso,
                          )?.zipRule.required ??
                          true)
                      ? 'Zip Code *'.tr
                      : 'Zip Code (optional)'.tr,
                  hintText:
                      Country.byIso(
                            controller.selectedCountryIso,
                          )?.zipRule.example.isNotEmpty ==
                          true
                      ? Country.byIso(
                          controller.selectedCountryIso,
                        )!.zipRule.example
                      : 'Enter your zip code'.tr,
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Colors.grey[400]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
              Obx(
                () => controller.zipError.value.isNotEmpty
                    ? Padding(
                        padding: EdgeInsets.only(top: 6.h, left: 4.w),
                        child: Text(
                          controller.zipError.value,
                          style: TextStyle(color: Colors.red, fontSize: 12.sp),
                        ),
                      )
                    : SizedBox.shrink(),
              ),

              SizedBox(height: 20.h),

              // Language: value is always the fixed key "English" / "Spanish",
              // never the translated text, so a locale change can't break it.
              InkWell(
                borderRadius: BorderRadius.circular(12.r),
                onTap: () => _showLanguageSheet(context, controller),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Select Language'.tr,
                    prefixIcon: Icon(Icons.language),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: Colors.grey[400]!),
                    ),
                  ),
                  child: Text(
                    controller.selectedLanguage.tr,
                    style: TextStyle(fontSize: 14.sp),
                  ),
                ),
              ),

              // ──────────────────────────────────────────────────────────────
              SizedBox(height: 32.h),

              // Info Card
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'Your information is secure and will only be used to connect you with other verified users.'
                            .tr,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

void _showLanguageSheet(BuildContext context, Onboardingcontroller controller) {
  const options = [
    ['English', 'en', 'English'],
    ['Spanish', 'es', 'Español'],
  ];
  final primary = Theme.of(context).colorScheme.primary;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            Text(
              'Select Language'.tr,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 12.h),
            for (final o in options)
              Builder(
                builder: (_) {
                  final selected = controller.selectedLanguage == o[0];
                  return InkWell(
                    borderRadius: BorderRadius.circular(12.r),
                    onTap: () {
                      controller.selectedLanguage = o[0];
                      Get.updateLocale(Locale(o[1]));
                      controller.update();
                      Navigator.pop(sheetContext);
                    },
                    child: Container(
                      margin: EdgeInsets.only(bottom: 8.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? primary.withOpacity(0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: selected ? primary : Colors.grey.shade300,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.language, size: 20.sp, color: primary),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              o[2],
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (selected)
                            Icon(
                              Icons.check_circle,
                              size: 20.sp,
                              color: primary,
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
  );
}
