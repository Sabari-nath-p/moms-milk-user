import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Utils/Countries.dart';

/// Bottom sheet to choose a country: search box, flag, name and phone code.
Future<void> showCountryPicker(
  BuildContext context, {
  String? selectedIso,
  required ValueChanged<Country> onSelected,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
    ),
    builder: (_) =>
        _CountryPickerSheet(selectedIso: selectedIso, onSelected: onSelected),
  );
}

class _CountryPickerSheet extends StatefulWidget {
  final String? selectedIso;
  final ValueChanged<Country> onSelected;

  const _CountryPickerSheet({
    required this.selectedIso,
    required this.onSelected,
  });

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  static const Color _ink = Color(0xFF231B1D);
  String _query = '';

  List<Country> get _filtered {
    final q = _query.trim().toLowerCase().replaceAll('+', '');
    final list = q.isEmpty
        ? List<Country>.from(Country.all)
        : Country.all
              .where(
                (c) =>
                    c.name.toLowerCase().contains(q) ||
                    c.iso.toLowerCase() == q ||
                    c.dial.replaceAll('+', '').startsWith(q),
              )
              .toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(top: 10.h, bottom: 14.h),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Select country'.tr,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 10.h),
              child: TextField(
                autofocus: false,
                onChanged: (v) => setState(() => _query = v),
                style: TextStyle(fontSize: 14.sp, color: _ink),
                decoration: InputDecoration(
                  hintText: 'Search country or code'.tr,
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey.shade500,
                  ),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFFF6F1F1),
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'No country found'.tr,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.only(bottom: 20.h),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        indent: 20.w,
                        endIndent: 20.w,
                        color: const Color(0xFFF0E8E8),
                      ),
                      itemBuilder: (_, i) {
                        final c = items[i];
                        final selected = c.iso == widget.selectedIso;
                        return InkWell(
                          onTap: () {
                            widget.onSelected(c);
                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 13.h,
                            ),
                            child: Row(
                              children: [
                                Text(c.flag, style: TextStyle(fontSize: 24.sp)),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: Text(
                                    c.name,
                                    style: TextStyle(
                                      fontSize: 14.5.sp,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected ? primary : _ink,
                                    ),
                                  ),
                                ),
                                Text(
                                  c.dial,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                if (selected) ...[
                                  SizedBox(width: 8.w),
                                  Icon(
                                    Icons.check,
                                    size: 18.sp,
                                    color: primary,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
