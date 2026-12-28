import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mommilk_user/Utils/Money.dart';

// A simple class to hold unit information.
class Unit {
  final String name;
  final double conversionFactorToMl;

  Unit({required this.name, required this.conversionFactorToMl});
}

class UnitInputField extends StatefulWidget {
  final TextEditingController controller;
  final String title;
  final Icon icon;
  final List<Unit>? inputUnitList;

  UnitInputField({
    super.key,
    required this.controller,
    required this.title,
    required this.icon,
    this.inputUnitList,
  });

  @override
  State<UnitInputField> createState() => _UnitInputFieldState();
}

class _UnitInputFieldState extends State<UnitInputField> {
  final TextEditingController _displayController = TextEditingController();

  // Default units
  List<Unit> _units = [
    Unit(name: 'ml', conversionFactorToMl: 1.0),
    Unit(name: 'oz', conversionFactorToMl: 29.5735),
  ];

  late Unit _selectedUnit;

  @override
  void initState() {
    super.initState();

    // 1️⃣ Replace units list FIRST before selecting default
    if (widget.inputUnitList != null && widget.inputUnitList!.isNotEmpty) {
      _units = widget.inputUnitList!;
    }

    // 2️⃣ Pick the default: ounces for US users, millilitres for others
    //    (only when this field offers both). Otherwise the first unit.
    _selectedUnit = _units.first;
    final hasOzMl =
        _units.any((u) => u.name == 'oz') && _units.any((u) => u.name == 'ml');
    if (hasOzMl) {
      final want = AppRegion.usesOunces ? 'oz' : 'ml';
      _selectedUnit = _units.firstWhere((u) => u.name == want);
    }

    // 3️⃣ Sync initial display from ML controller
    if (widget.controller.text.isNotEmpty) {
      _updateDisplayFromMl();
    }

    // 4️⃣ Listen for external changes
    widget.controller.addListener(_updateDisplayFromMl);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateDisplayFromMl);
    _displayController.dispose();
    super.dispose();
  }

  void _updateMlFromDisplay(String displayText) {
    final displayValue = double.tryParse(displayText) ?? 0.0;
    final mlValue = displayValue * _selectedUnit.conversionFactorToMl;

    widget.controller.removeListener(_updateDisplayFromMl);
    widget.controller.text = mlValue.toStringAsFixed(2);
    widget.controller.addListener(_updateDisplayFromMl);
  }

  void _updateDisplayFromMl() {
    final mlValue = double.tryParse(widget.controller.text) ?? 0.0;
    final displayValue = mlValue / _selectedUnit.conversionFactorToMl;

    final newText = displayValue > 0 ? displayValue.toStringAsFixed(2) : '';

    if (_displayController.text != newText) {
      _displayController.text = newText;
    }
  }

  void _onUnitChanged(Unit? newUnit) {
    if (newUnit != null) {
      setState(() => _selectedUnit = newUnit);
      _updateDisplayFromMl();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _displayController,
      onChanged: _updateMlFromDisplay,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      style: TextStyle(fontSize: 16.sp),

      decoration: InputDecoration(
        labelText: widget.title,
        prefixIcon: widget.icon,

        // Opens right under the field (a plain DropdownButton opened its
        // menu over the field and could jump to the top of the screen).
        suffixIcon: PopupMenuButton<Unit>(
          position: PopupMenuPosition.under,
          offset: const Offset(0, 4),
          initialValue: _selectedUnit,
          onSelected: _onUnitChanged,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          itemBuilder: (_) => _units
              .map(
                (u) => PopupMenuItem<Unit>(
                  value: u,
                  child: Text(u.name, style: TextStyle(fontSize: 15.sp)),
                ),
              )
              .toList(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _selectedUnit.name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(Icons.arrow_drop_down_rounded, color: Colors.black),
              ],
            ),
          ),
        ),

        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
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
    );
  }
}
