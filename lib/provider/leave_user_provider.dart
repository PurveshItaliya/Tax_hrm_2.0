// ignore_for_file: use_build_context_synchronously, strict_top_level_inference, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tax_hrm/api/leaveapi.dart';
import 'package:tax_hrm/api/leavesapi.dart';
import 'package:tax_hrm/api/eventsapi.dart';
import 'package:tax_hrm/models/createcguid.dart';
import 'package:tax_hrm/models/employes/getemployes.dart';
import 'package:tax_hrm/models/fixeddat.dart';
import 'package:tax_hrm/models/leaveM/getleavemaster.dart';
import 'package:tax_hrm/models/leavetype/getuserList.dart';
import 'package:tax_hrm/page/bottom_bar_screen.dart';
import 'package:tax_hrm/provider/empprovider.dart';
import 'package:tax_hrm/utils/colorsfile.dart';
import 'package:tax_hrm/provider/language_provider.dart';
import 'package:tax_hrm/utils/navigation.dart';
import 'package:tax_hrm/widigets/toastmessage.dart';

class LeaveUserProvider extends ChangeNotifier {
  // ==================== LOADING STATES ====================
  bool islodering = false;
  bool get isloderings => islodering;

  setloading(bool value) {
    islodering = value;
    notifyListeners();
  }

  // ==================== EDIT MODE ====================
  bool isEditMode = false;
  String? editingLeaveCguid;
  int? editingLeaveId;
  int? editingLeaveEmpId;

  // ==================== FORM CONTROLLERS ====================
  TextEditingController txtLeaveStartDate = TextEditingController(
    text: DateFormat('dd-MM-yyyy').format(DateTime.now()),
  );
  TextEditingController txtLeaveEndDate = TextEditingController(
    text: DateFormat('dd-MM-yyyy').format(DateTime.now()),
  );
  TextEditingController txtReason = TextEditingController();

  // ==================== DATE VARIABLES ====================
  DateTime selectedFromDate = DateTime.now();
  DateTime selectedToDate = DateTime.now();

  // ==================== LEAVE TYPE SELECTION ====================
  int selectedIndex = 0;
  final List<String> leaveType = ["Full Day", "1st Half", "2nd Half"];

  bool get isFullDay => selectedIndex == 0;
  bool get isFirstHalf => selectedIndex == 1;
  bool get isSecondHalf => selectedIndex == 2;

  String get selectedLeaveDuration => leaveType[selectedIndex];
  String get selectedDayType {
    if (isFullDay) return 'Full Day';
    if (isFirstHalf) return 'First Half';
    return 'Second Half';
  }

  // ==================== LEAVE TYPES FROM API ====================
  List<GetLeaveMaster> leaveTypeList = [];
  GetLeaveMaster? selectedLeaveTypeData;
  GetLeaveMaster? leaveTypeData;
  String? selectedLeaveTypeName;
  GetLeaveMaster? slTypeData;

  Employeelists? selectedEmployee;

  // Getters
  Employeelists? get getSelectedEmployee => selectedEmployee;

  String? selectedLeaveStatusName;
  List<GetLeaveStatus> leaveStatusList = [
    GetLeaveStatus('P', 'Pending'),
    GetLeaveStatus('A', 'Approved'),
    GetLeaveStatus('R', 'Reject'),
  ];

  // ==================== LEAVE COUNTING ====================
  String showGainCounting = '0';
  String showUsedCounting = '0';
  String showEligibleCounting = '0';

  String showPaidLeaves = '0';
  String showTotalGainPaidLeaves = '0';

  String showLimitStartDate = '';
  String showLimitEndDate = '';

  // ==================== USER LEAVES ====================
  List<LeaveListData> userLeaves = [];

  // ==================== FORM VALIDATION ====================
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;

  // ==================== LEAVE TYPE BUTTON ====================
  void leaveTypeButtonFunction(int index) {
    selectedIndex = index;
    notifyListeners();
  }

  // ==================== LOAD LEAVE TYPES FROM API ====================
  Future<void> loadLeaveTypes() async {
    try {
      final result = await LeaveMasterApiService().getLeaveMlist();
      leaveTypeList = result;
      setPaidLeaveTypeData();
      notifyListeners();
    } catch (e) {
      /* ignored */
    }
  }

  // ==================== LOAD USER LEAVES ====================
  Future<void> loadUserLeaves() async {
    try {
      final result = await LeaveApiService().userLeaveList();
      userLeaves = result;
      notifyListeners();
    } catch (e) {
      /* ignored */
    }
  }

  // ==================== LOAD PAID LEAVE SUMMARY ====================
  Future<void> loadPaidLeaveSummary() async {
    try {
      await loadLeaveTypes();
      await loadUserLeaves();
      _calculatePaidLeaveSummary();
    } catch (e) {
      /* ignored */
    }
  }

  // ==================== LOAD LEAVE DATA ====================
  Future<void> loadLeaveData(
    context, {
    bool isEdit = false,
    dynamic leaveData,
  }) async {
    try {
      setloading(true);
      resetForm();
      final empProvider = Provider.of<EmployeMastServices>(
        context,
        listen: false,
      );
      await loadLeaveTypes();
      await loadUserLeaves();
      final bool isAdmin = curentUser is Map &&
          (curentUser['Role']?.toString().toLowerCase() == 'admin' ||
              curentUser['Role']?.toString().toLowerCase() == 'sub-admin' ||
              curentUser['role']?.toString().toLowerCase() == 'admin' ||
              curentUser['role']?.toString().toLowerCase() == 'sub-admin');
      if (isAdmin || curentUser['Role'] == 'Admin') {
        await empProvider.getAllEmployesData();
      }
      if (isEdit && leaveData != null) {
        setEditLeaveData(leaveData, empProvider);
      } else if (!isEdit && leaveData != null) {
        setPrefillLeaveData(leaveData, empProvider);
      }
      setloading(false);
    } catch (e) {
      setloading(false);
    }
  }

  // ==================== SET PREFILL LEAVE DATA (e.g. from AI) ====================
  void setPrefillLeaveData(dynamic leaveData, dynamic empProvider) {
    isEditMode = false;
    editingLeaveCguid = null;
    editingLeaveId = null;
    editingLeaveEmpId = null;

    dynamic getValue(String key1, [String? key2]) {
      if (leaveData is Map) {
        return leaveData[key1] ?? (key2 != null ? leaveData[key2] : null);
      }
      try {
        if (key1 == 'fromDate') return leaveData.fromDate;
        if (key1 == 'toDate') return leaveData.toDate;
        if (key1 == 'dayType') return leaveData.dayType;
        if (key1 == 'remarks') return leaveData.remarks ?? (key2 == 'reason' ? leaveData.reason : null);
        if (key1 == 'leaveTypeFName') return leaveData.leaveTypeFName ?? (key2 == 'leaveType' ? leaveData.leaveType : null);
      } catch (_) {}
      return null;
    }

    final fromVal = getValue('fromDate', 'startDate');
    final toVal = getValue('toDate', 'endDate');
    final dayTypeVal = getValue('dayType')?.toString().trim();
    final reasonVal = getValue('remarks', 'reason')?.toString().trim();
    final typeNameVal = getValue('leaveTypeFName', 'leaveType')?.toString().trim();

    // Parse dates
    selectedFromDate = _parseLeaveDate(fromVal) ?? DateTime.now();
    selectedToDate = _parseLeaveDate(toVal) ?? selectedFromDate;

    // Set text controllers
    txtLeaveStartDate.text = DateFormat('dd-MM-yyyy').format(selectedFromDate);
    txtLeaveEndDate.text = DateFormat('dd-MM-yyyy').format(selectedToDate);
    txtReason.text = reasonVal ?? '';

    // ==================== EMPLOYEE RESOLUTION (Admin Side) ====================
    final empIdVal = _parseInt(getValue('empId', 'employeeId'));
    final empNameVal = getValue('employeeName', 'empName')?.toString().trim();
    final rawEmployee = (leaveData is Map) ? leaveData['employee'] : null;

    selectedEmployee = null;

    final List<Employeelists> candidateEmployees = [];
    if (empProvider != null) {
      if (empProvider.emplists is List<Employeelists>) {
        candidateEmployees.addAll(empProvider.emplists as List<Employeelists>);
      }
      if (empProvider.allemployes is List<Employeelists>) {
        for (var e in (empProvider.allemployes as List<Employeelists>)) {
          if (!candidateEmployees.any((c) => c.id == e.id)) {
            candidateEmployees.add(e);
          }
        }
      }
    }

    // 1. Match by ID
    if (empIdVal != null && empIdVal > 0) {
      for (var e in candidateEmployees) {
        if (e.id == empIdVal) {
          selectedEmployee = e;
          break;
        }
      }
    }

    // 2. Match by Employee Name if not found
    if (selectedEmployee == null && empNameVal != null && empNameVal.isNotEmpty) {
      final target = empNameVal.toLowerCase();

      // Exact full name or first name match
      for (var e in candidateEmployees) {
        final first = (e.firstName ?? '').trim().toLowerCase();
        final last = (e.lastName ?? '').trim().toLowerCase();
        final full = '$first $last'.trim();
        if (full == target || first == target) {
          selectedEmployee = e;
          break;
        }
      }

      // Partial / contains match
      if (selectedEmployee == null) {
        for (var e in candidateEmployees) {
          final first = (e.firstName ?? '').trim().toLowerCase();
          final last = (e.lastName ?? '').trim().toLowerCase();
          final full = '$first $last'.trim();
          if (full.contains(target) || (target.length >= 3 && target.contains(full))) {
            selectedEmployee = e;
            break;
          }
        }
      }
    }

    // 3. Fallback to raw passed employee object if provided
    if (selectedEmployee == null && rawEmployee is Employeelists) {
      selectedEmployee = rawEmployee;
    }

    // Ensure matched employee is present in empProvider.emplists for dropdown display
    if (selectedEmployee != null) {
      editingLeaveEmpId = selectedEmployee!.id;
      if (empProvider != null && empProvider.emplists is List<Employeelists>) {
        final list = empProvider.emplists as List<Employeelists>;
        if (!list.any((e) => e.id == selectedEmployee!.id)) {
          list.add(selectedEmployee!);
        }
      }
    }

    // Set status (default to Approved for Admin)
    final approveStatus = getValue('approveStatus')?.toString();
    if (approveStatus != null && approveStatus.isNotEmpty) {
      for (var j in leaveStatusList) {
        if (j.keys == approveStatus || j.values.toLowerCase() == approveStatus.toLowerCase()) {
          selectedLeaveStatusName = j.values;
          break;
        }
      }
    }
    if (selectedLeaveStatusName == null &&
        curentUser is Map &&
        (curentUser['Role']?.toString().toLowerCase() == 'admin' ||
            curentUser['Role']?.toString().toLowerCase() == 'sub-admin' ||
            curentUser['role']?.toString().toLowerCase() == 'admin' ||
            curentUser['role']?.toString().toLowerCase() == 'sub-admin')) {
      selectedLeaveStatusName = 'Approved';
    }

    // Set leave duration / day type (Full Day / First Half / Second Half)
    final dtLower = (dayTypeVal ?? '').toLowerCase();
    if (dtLower.contains('1st') || dtLower.contains('first')) {
      selectedIndex = 1;
    } else if (dtLower.contains('2nd') || dtLower.contains('second')) {
      selectedIndex = 2;
    } else {
      selectedIndex = 0;
    }

    // Set matching leave type from API list
    if (typeNameVal != null && typeNameVal.isNotEmpty && leaveTypeList.isNotEmpty) {
      final query = typeNameVal.toLowerCase();
      try {
        selectedLeaveTypeData = leaveTypeList.firstWhere(
          (element) =>
              (element.leaveTypeFName ?? '').toLowerCase() == query ||
              (element.leaveTypeFName ?? '').toLowerCase().contains(query),
        );
        selectedLeaveTypeName = selectedLeaveTypeData?.leaveTypeFName;
      } catch (_) {
        selectedLeaveTypeData = leaveTypeList.first;
        selectedLeaveTypeName = selectedLeaveTypeData?.leaveTypeFName;
      }
    }

    // Calculate eligible leave
    _calculateEligibleLeave();

    notifyListeners();
  }

  // ==================== SET EDIT LEAVE DATA ====================
  void setEditLeaveData(dynamic leaveData, dynamic empProvider) {
    isEditMode = true;
    dynamic getValue(String key1, [String? key2]) {
      if (leaveData is Map) {
        return leaveData[key1] ?? (key2 != null ? leaveData[key2] : null);
      }
      try {
        if (key1 == 'cguid') return leaveData.cguid;
        if (key1 == 'empLeaveId') return leaveData.empLeaveId;
        if (key1 == 'empId') return leaveData.empId;
        if (key1 == 'fromDate') return leaveData.fromDate;
        if (key1 == 'toDate') return leaveData.toDate;
        if (key1 == 'dayType') return leaveData.dayType;
        if (key1 == 'remarks') return leaveData.remarks;
        if (key1 == 'leaveTypeFName') return leaveData.leaveTypeFName;
        if (key1 == 'approveStatus') return leaveData.approveStatus;
      } catch (_) {}
      return null;
    }

    editingLeaveCguid = getValue('cguid')?.toString();
    editingLeaveId = _parseInt(getValue('empLeaveId'));
    editingLeaveEmpId = _parseInt(getValue('empId'));

    // Parse dates
    selectedFromDate = _parseLeaveDate(getValue('fromDate')) ?? DateTime.now();
    selectedToDate = _parseLeaveDate(getValue('toDate')) ?? DateTime.now();

    // Set text controllers
    txtLeaveStartDate.text = DateFormat('dd-MM-yyyy').format(selectedFromDate);
    txtLeaveEndDate.text = DateFormat('dd-MM-yyyy').format(selectedToDate);
    txtReason.text = getValue('remarks')?.toString() ?? '';

    for (var i in empProvider.allemployes) {
      if (i.id == editingLeaveEmpId) {
        selectedEmployee = i;
      }
    }

    final approveStatus = getValue('approveStatus');
    for (var j in leaveStatusList) {
      if (j.keys == approveStatus) {
        selectedLeaveStatusName = j.values;
      }
    }

    // Set leave type (Full Day / Half Day)
    final dtStr = getValue('dayType')?.toString();
    if (dtStr == 'Full Day') {
      selectedIndex = 0;
    } else if (dtStr == 'First Half') {
      selectedIndex = 1;
    } else if (dtStr == 'Second Half') {
      selectedIndex = 2;
    } else {
      // Default to Full Day if unknown
      selectedIndex = 0;
    }

    // Set selected leave type
    selectedLeaveTypeName = getValue('leaveTypeFName')?.toString();
    if (selectedLeaveTypeName != null && leaveTypeList.isNotEmpty) {
      selectedLeaveTypeData = leaveTypeList.firstWhere(
        (element) => element.leaveTypeFName == selectedLeaveTypeName,
        orElse: () => leaveTypeList.first,
      );
    }

    // Calculate eligible leave
    _calculateEligibleLeave();

    notifyListeners();
  }

  // ==================== SELECT LEAVE TYPE ====================
  void selectLeaveType(String? value) {
    if (value != null && leaveTypeList.isNotEmpty) {
      selectedLeaveTypeData = leaveTypeList.firstWhere(
        (element) => element.leaveTypeFName == value,
        orElse: () => leaveTypeList.first,
      );
      selectedLeaveTypeName = value;
      _calculateEligibleLeave();
      notifyListeners();
    }
  }

  void selectLeaveStatus(String? value) {
    if (value != null && leaveStatusList.isNotEmpty) {
      selectedLeaveStatusName = value;
      notifyListeners();
    }
  }

  // ==================== HELPER METHODS ====================
  double parseLeaveCount(dynamic value) {
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  int? _parseInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }

  bool _isApprovedStatus(dynamic value) {
    final status = value?.toString().trim().toUpperCase();
    return status == 'A' || status == 'APPROVED';
  }

  DateTime? _parseLeaveDate(dynamic value) {
    final dateText = value?.toString().trim();
    if (dateText == null || dateText.isEmpty) return null;

    final parsedDate = DateTime.tryParse(dateText);
    if (parsedDate != null) return parsedDate;

    for (final pattern in ['dd-MM-yyyy', 'dd/MM/yyyy', 'MM/dd/yyyy']) {
      try {
        return DateFormat(pattern).parseStrict(dateText);
      } catch (_) {
        /* ignored */
      }
    }
    return null;
  }

  String formatLeaveCount(double value) {
    return _formatNumber(value);
  }

  void setPaidLeaveTypeData() {
    slTypeData = null;
    for (var element in leaveTypeList) {
      final leaveTypeName = element.leaveTypeFName
          ?.toString()
          .trim()
          .toUpperCase();
      final leaveTypeValue = element.leaveType?.toString().trim().toUpperCase();

      if (leaveTypeName == 'PAID LEAVE' || leaveTypeValue == 'PAID') {
        slTypeData = element;
        return;
      }
    }
  }

  double selectedLeaveGainLimit(leavesData) {
    if (leavesData == null) return 0;
    switch (leavesData!.leaveLimit) {
      case 'Monthly':
        return parseLeaveCount(leavesData!.monthly);
      case 'Quarterly':
        return parseLeaveCount(leavesData!.quarterly);
      case 'HalfYearly':
        return parseLeaveCount(leavesData!.halfYear);
      case 'Yearly':
        return parseLeaveCount(leavesData!.yearlyLimit);
      default:
        return 0;
    }
  }

  List<DateTime>? _getLimitDateRange(GetLeaveMaster? leaveTypeData) {
    if (leaveTypeData == null) return null;
    int year = selectedFromDate.year;
    int currentMonth = selectedFromDate.month;

    switch (leaveTypeData.leaveLimit) {
      case 'Monthly':
        return [
          DateTime(year, currentMonth, 1),
          DateTime(year, currentMonth + 1, 0),
        ];
      case 'Quarterly':
        if (currentMonth >= 1 && currentMonth <= 3) {
          return [DateTime(year, 1, 1), DateTime(year, 3, 31)];
        } else if (currentMonth >= 4 && currentMonth <= 6) {
          return [DateTime(year, 4, 1), DateTime(year, 6, 30)];
        } else if (currentMonth >= 7 && currentMonth <= 9) {
          return [DateTime(year, 7, 1), DateTime(year, 9, 30)];
        } else {
          return [DateTime(year, 10, 1), DateTime(year, 12, 31)];
        }
      case 'HalfYearly':
        if (currentMonth >= 1 && currentMonth <= 6) {
          return [DateTime(year, 1, 1), DateTime(year, 6, 30)];
        } else {
          return [DateTime(year, 7, 1), DateTime(year, 12, 31)];
        }
      case 'Yearly':
        return [DateTime(year, 1, 1), DateTime(year, 12, 31)];
      default:
        return null;
    }
  }

  bool isLeaveInSelectedLimit(DateTime leaveDate) {
    if (selectedLeaveTypeData == null) return false;
    return isLeaveInLimit(leaveDate, selectedLeaveTypeData!);
  }

  bool isLeaveInLimit(DateTime leaveDate, GetLeaveMaster leaveTypeData) {
    final range = _getLimitDateRange(leaveTypeData);
    if (range == null) return false;

    DateTime startDate = range[0];
    DateTime endDate = range[1];

    DateTime normalizedLeaveDate = DateTime(
      leaveDate.year,
      leaveDate.month,
      leaveDate.day,
    );
    DateTime normalizedStart = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );
    DateTime normalizedEnd = DateTime(endDate.year, endDate.month, endDate.day);

    return !normalizedLeaveDate.isBefore(normalizedStart) &&
        !normalizedLeaveDate.isAfter(normalizedEnd);
  }

  // ==================== CALCULATE ELIGIBLE LEAVE ====================
  void _calculateEligibleLeave() {
    _resetEligibleLeaveCounts();
    if (selectedLeaveTypeData == null) {
      notifyListeners();
      return;
    }

    final selectedEmpId = _selectedEligibilityEmployeeId;
    if (selectedEmpId == null) {
      notifyListeners();
      return;
    }

    final range = _getLimitDateRange(selectedLeaveTypeData);
    if (range != null) {
      showLimitStartDate = DateFormat('dd-MM-yyyy').format(range[0]);
      showLimitEndDate = DateFormat('dd-MM-yyyy').format(range[1]);
    } else {
      showLimitStartDate = '';
      showLimitEndDate = '';
    }

    List<LeaveListData> filterLeaveList = [];

    for (var i in userLeaves) {
      if (range != null) {
        final leaveFrom = _parseLeaveDate(i.fromDate);
        final leaveTo =
            _parseLeaveDate(i.toDate) ??
            leaveFrom; // Fallback to fromDate if toDate is null

        if (leaveFrom != null && leaveTo != null) {
          final normalizedFrom = DateTime(
            leaveFrom.year,
            leaveFrom.month,
            leaveFrom.day,
          );
          final normalizedTo = DateTime(
            leaveTo.year,
            leaveTo.month,
            leaveTo.day,
          );
          final limitStart = DateTime(
            range[0].year,
            range[0].month,
            range[0].day,
          );
          final limitEnd = DateTime(
            range[1].year,
            range[1].month,
            range[1].day,
          );

          if (!normalizedFrom.isBefore(limitStart) &&
              !normalizedTo.isAfter(limitEnd)) {
            filterLeaveList.add(i);
          }
        }
      }
    }

    final gainLeave = selectedLeaveGainLimit(selectedLeaveTypeData);
    double usedLeave = 0;

    for (var element in filterLeaveList) {
      // Skip the current leave being edited
      final elementEmpId = _parseInt(element.empId);
      final elementLeaveId = _parseInt(element.empLeaveId);
      final elementLeaveTypeId = _parseInt(element.leaveTypeId);

      if (curentUser['Role'] != 'Admin' &&
          isEditMode &&
          editingLeaveEmpId == selectedEmpId &&
          editingLeaveId == elementLeaveId) {
        continue;
      }

      final matchByName =
          element.leaveTypeFName != null &&
          selectedLeaveTypeData!.leaveTypeFName != null &&
          element.leaveTypeFName!.toString().trim().toUpperCase() ==
              selectedLeaveTypeData!.leaveTypeFName!
                  .toString()
                  .trim()
                  .toUpperCase();

      if (elementEmpId == selectedEmpId &&
          _isApprovedStatus(element.approveStatus) &&
          (elementLeaveTypeId == selectedLeaveTypeData!.leaveTypeId ||
              matchByName)) {
        final leaveDate = _parseLeaveDate(element.fromDate);
        if (leaveDate != null && isLeaveInSelectedLimit(leaveDate)) {
          usedLeave += parseLeaveCount(element.leaveDays);
        }
      }
    }

    showGainCounting = formatLeaveCount(gainLeave);
    showUsedCounting = formatLeaveCount(usedLeave);
    showEligibleCounting = formatLeaveCount(gainLeave - usedLeave);

    notifyListeners();
  }

  void _resetEligibleLeaveCounts() {
    showGainCounting = '0';
    showUsedCounting = '0';
    showEligibleCounting = '0';
    showLimitStartDate = '';
    showLimitEndDate = '';
  }

  int? get _selectedEligibilityEmployeeId {
    if (curentUser['Role'] == 'Admin') {
      return selectedEmployee?.id;
    }
    return curentUser['Id'];
  }

  int get _selectedSubmitEmployeeId {
    if (curentUser['Role'] == 'Admin') {
      return selectedEmployee?.id ?? 0;
    }
    return curentUser['Id'];
  }

  String get _selectedLeaveStatusKey {
    if (curentUser['Role'] != 'Admin' || selectedLeaveStatusName == null) {
      return 'P';
    }

    return leaveStatusList
        .firstWhere(
          (element) => element.values == selectedLeaveStatusName,
          orElse: () => leaveStatusList.first,
        )
        .keys;
  }

  void _calculatePaidLeaveSummary() {
    showTotalGainPaidLeaves = '0';
    showPaidLeaves = '0';

    setPaidLeaveTypeData();
    if (slTypeData == null) {
      notifyListeners();
      return;
    }

    final gainLeave = selectedLeaveGainLimit(slTypeData);
    double usedLeave = 0;

    for (var element in userLeaves) {
      final matchByName =
          element.leaveTypeFName != null &&
          slTypeData!.leaveTypeFName != null &&
          element.leaveTypeFName!.toString().trim().toUpperCase() ==
              slTypeData!.leaveTypeFName!.toString().trim().toUpperCase();

      if (element.empId == curentUser['Id'] &&
          element.approveStatus == 'A' &&
          (element.leaveTypeId == slTypeData!.leaveTypeId || matchByName)) {
        final leaveDate = DateTime.tryParse(element.fromDate.toString());
        if (leaveDate != null && isLeaveInLimit(leaveDate, slTypeData!)) {
          usedLeave += parseLeaveCount(element.leaveDays);
        }
      }
    }

    showTotalGainPaidLeaves = formatLeaveCount(gainLeave);
    showPaidLeaves = formatLeaveCount(usedLeave);
    notifyListeners();
  }

  String _formatNumber(double value) {
    return value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);
  }

  // ==================== RESET FORM ====================
  void resetForm() {
    isEditMode = false;
    editingLeaveCguid = null;
    editingLeaveId = null;
    editingLeaveEmpId = null;
    selectedFromDate = DateTime.now();
    selectedToDate = DateTime.now();
    txtLeaveStartDate.text = DateFormat('dd-MM-yyyy').format(selectedFromDate);
    txtLeaveEndDate.text = DateFormat('dd-MM-yyyy').format(selectedToDate);
    txtReason.clear();
    selectedIndex = 0;
    selectedLeaveTypeData = null;
    selectedLeaveTypeName = null;
    showGainCounting = '0';
    showUsedCounting = '0';
    showLimitStartDate = '';
    showLimitEndDate = '';
    selectedEmployee = null;
    selectedLeaveStatusName = null;
    showEligibleCounting = '0';
    autovalidateMode = AutovalidateMode.disabled;
    notifyListeners();
  }

  // ==================== CALCULATE LEAVE DAYS ====================
  double _calculateDurationCounts() {
    if (_isSameDate(selectedFromDate, selectedToDate)) {
      return isFullDay ? 1 : 0.5;
    } else {
      DateTime from = DateTime(
        selectedFromDate.year,
        selectedFromDate.month,
        selectedFromDate.day,
      );
      DateTime to = DateTime(
        selectedToDate.year,
        selectedToDate.month,
        selectedToDate.day,
      );
      int totalDays = to.difference(from).inDays + 1;
      return isFullDay ? totalDays.toDouble() : totalDays / 2;
    }
  }

  // ==================== SUBMIT NEW LEAVE ====================
  Future<void> addHandleSubmit(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (islodering) return;

    try {
      setloading(true);
      FocusManager.instance.primaryFocus?.unfocus();
      autovalidateMode = AutovalidateMode.always;

      if (formKey.currentState!.validate()) {
        if (curentUser['Role'] == 'Admin' && selectedEmployee == null) {
          showtoastmessage('Select Employee');
          return;
        }

        if (selectedLeaveTypeData == null) {
          showtoastmessage('Select Leave Type');
          return;
        }

        final durationCounts = _calculateDurationCounts();
        final allowleave = double.tryParse(showEligibleCounting) ?? 0;

        if (allowleave < durationCounts) {
          showtoastmessage('You cannot apply leave more than eligible leave');
          return;
        }

        String setGuid = generateCustomUuid();
        String dayType = selectedDayType;

        await LeaveMasterApiService()
            .applyLeave(
              setEmployeId: _selectedSubmitEmployeeId,
              leaveTypeCguids: selectedLeaveTypeData?.cguid ?? '',
              fromdate: selectedFromDate.toString(),
              leaveTypeid: selectedLeaveTypeData?.leaveTypeId ?? 0,
              leaveYears: DateTime.now().year,
              leavedec: durationCounts,
              remarks: txtReason.text,
              sendCguid: setGuid,
              todate: selectedToDate.toString(),
              leaveStatusSet: _selectedLeaveStatusKey,
              dayType: dayType,
            )
            .then((value) async {
              if (value.success == true) {
                bool isAdmin = curentUser['Role'] == 'Admin';
                String custIdBase = curentUser is Map
                    ? curentUser['CustId']?.toString() ??
                          curentUser['custid']?.toString() ??
                          ''
                    : '';
                String companyId =
                    selectedcurentcompany?.companyId?.toString() ?? '';

                String targetTopic;
                String titleName;
                String userName;
                if (isAdmin) {
                  targetTopic =
                      '${custIdBase}_${companyId}_$_selectedSubmitEmployeeId';
                  String fName = selectedEmployee?.firstName ?? '';
                  String lName = selectedEmployee?.lastName ?? '';
                  userName = '$fName $lName'.trim().toUpperCase();
                  titleName = 'USER $userName';
                } else {
                  targetTopic = 'ALL_ADMIN_${custIdBase}_$companyId';
                  String fName = curentUser['FirstName']?.toString() ?? '';
                  String lName = curentUser['LastName']?.toString() ?? '';
                  userName = '$fName $lName'.trim().toUpperCase();
                  String fullCompanyName =
                      selectedcurentcompany?.companyName?.toString() ??
                      'COMPANY';
                  titleName = fullCompanyName.trim().split(' ').first;
                }

                String formatDateStr(DateTime? d) {
                  if (d == null) return '';
                  try {
                    return DateFormat('dd/MM/yyyy').format(d);
                  } catch (_) {
                    return d.toString();
                  }
                }

                String formattedFrom = formatDateStr(selectedFromDate);
                String formattedTo = formatDateStr(selectedToDate);

                await EventsApiClass().sendPushNotification(
                  title: '$userName Leave Applied',
                  description:
                      '$userName leave request from $formattedFrom to $formattedTo has been submitted.',
                  topicOverride: targetTopic,
                  custIdOverride: targetTopic,
                  topicTitleOverride: titleName,
                );
              }
              showtoastmessage('Leave applied successfully');
              resetForm();
              nextScreen(context, AnimatedBottomBar(), onthenValue: (val) {});
              autovalidateMode = AutovalidateMode.disabled;
            })
            .catchError((error) {
              showtoastmessage('Error applying leave: $error');
            });
      }
    } catch (e) {
      showtoastmessage('Error applying leave');
    } finally {
      setloading(false);
    }
  }

  // ==================== UPDATE EXISTING LEAVE ====================
  Future<void> updateHandleSubmit(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (islodering) return;

    try {
      setloading(true);
      FocusManager.instance.primaryFocus?.unfocus();

      if (formKey.currentState!.validate()) {
        if (curentUser['Role'] == 'Admin' && selectedEmployee == null) {
          showtoastmessage('Select Employee');
          return;
        }

        if (selectedLeaveTypeData == null) {
          showtoastmessage('Select Leave Type');
          return;
        }

        final durationCounts = _calculateDurationCounts();
        final allowleave = double.tryParse(showEligibleCounting) ?? 0;

        if (allowleave < durationCounts) {
          showtoastmessage('You cannot apply leave more than eligible leave');
          return;
        }

        String dayType = selectedDayType;

        // Call update API (adjust according to your API structure)
        await LeaveMasterApiService()
            .updateLeave(
              sendCguid: editingLeaveCguid ?? '',
              setEmpid: _selectedSubmitEmployeeId,
              leaveTypeCguids: selectedLeaveTypeData?.cguid ?? '',
              fromdate: selectedFromDate.toString(),
              leaveTypeid: selectedLeaveTypeData?.leaveTypeId ?? 0,
              leaveYears: DateTime.now().year,
              leavedec: durationCounts,
              remarks: txtReason.text,
              todate: selectedToDate.toString(),
              leaveStatus: _selectedLeaveStatusKey,
              dayType: dayType,
            )
            .then((value) async {
              if (value.success == true) {
                bool isAdmin = curentUser['Role'] == 'Admin';
                String custIdBase = curentUser is Map
                    ? curentUser['CustId']?.toString() ??
                          curentUser['custid']?.toString() ??
                          ''
                    : '';
                String companyId =
                    selectedcurentcompany?.companyId?.toString() ?? '';

                String targetTopic;
                String titleName;
                String userName;
                if (isAdmin) {
                  targetTopic =
                      '${custIdBase}_${companyId}_$_selectedSubmitEmployeeId';
                  String fName = selectedEmployee?.firstName ?? '';
                  String lName = selectedEmployee?.lastName ?? '';
                  userName = '$fName $lName'.trim().toUpperCase();
                  titleName = 'USER $userName';
                } else {
                  targetTopic = 'ALL_ADMIN_${custIdBase}_$companyId';
                  String fName = curentUser['FirstName']?.toString() ?? '';
                  String lName = curentUser['LastName']?.toString() ?? '';
                  userName = '$fName $lName'.trim().toUpperCase();
                  String fullCompanyName =
                      selectedcurentcompany?.companyName?.toString() ??
                      'COMPANY';
                  titleName = fullCompanyName.trim().split(' ').first;
                }

                String formatDateStr(DateTime? d) {
                  if (d == null) return '';
                  try {
                    return DateFormat('dd/MM/yyyy').format(d);
                  } catch (_) {
                    return d.toString();
                  }
                }

                String formattedFrom = formatDateStr(selectedFromDate);
                String formattedTo = formatDateStr(selectedToDate);

                await EventsApiClass().sendPushNotification(
                  title: '$userName Leave Updated',
                  description:
                      '$userName leave request from $formattedFrom to $formattedTo has been updated.',
                  topicOverride: targetTopic,
                  custIdOverride: targetTopic,
                  topicTitleOverride: titleName,
                );
              }
              showtoastmessage('Leave updated successfully');
              resetForm();
              nextScreen(context, AnimatedBottomBar(), onthenValue: (val) {});
              autovalidateMode = AutovalidateMode.disabled;
            })
            .catchError((error) {
              showtoastmessage('Error updating leave: $error');
            });
      }
    } catch (e) {
      showtoastmessage('Error updating leave');
    } finally {
      setloading(false);
    }
  }

  // ==================== DATE PICKER ====================
  Future<void> pickStartDate(
    BuildContext context,
    Size size,
    bool setFirstDate,
  ) async {
    final today = DateTime.now();
    final currentDate = DateTime(today.year, today.month, today.day);
    final firstSelectableDate = setFirstDate
        ? isEditMode && selectedFromDate.isBefore(currentDate)
              ? selectedFromDate
              : currentDate
        : selectedFromDate;

    final picked = await showDatePicker(
      context: context,
      locale: Locale(LanguageProvider.currentLanguageCode),
      initialDate: setFirstDate ? selectedFromDate : selectedToDate,
      firstDate: firstSelectableDate,
      lastDate: DateTime(2140),
      selectableDayPredicate: (DateTime val) => val.weekday != 7,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: ColorConst.themeColor,
              onPrimary: ColorConst.white,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: ColorConst.themeColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    if (setFirstDate) {
      if (picked.isBefore(selectedToDate) ||
          _isSameDate(picked, selectedToDate)) {
        selectedFromDate = picked;
        txtLeaveStartDate.text = DateFormat(
          'dd-MM-yyyy',
        ).format(selectedFromDate);
      } else {
        selectedFromDate = picked;
        selectedToDate = picked;
        txtLeaveStartDate.text = DateFormat(
          'dd-MM-yyyy',
        ).format(selectedFromDate);
        txtLeaveEndDate.text = DateFormat('dd-MM-yyyy').format(selectedToDate);
      }
    } else {
      if (picked.isAfter(selectedFromDate) ||
          _isSameDate(picked, selectedFromDate)) {
        selectedToDate = picked;
        txtLeaveEndDate.text = DateFormat('dd-MM-yyyy').format(selectedToDate);
      } else {
        showtoastmessage('End date cannot be before Start date');
      }
    }

    // Recalculate eligible leave when dates change
    _calculateEligibleLeave();
    notifyListeners();
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void selectEmployee(Employeelists? employee) {
    selectedEmployee = employee;
    if (selectedLeaveTypeData == null) {
      notifyListeners();
      return;
    }
    _calculateEligibleLeave();
  }

  // Future<void> loadLeaveDataForEmployee(int? empId) async {
  // if (empId == null) return;
  // setloading(true);
  // try {
  //   await loadLeaveTypes();
  //   await loadUserLeavesForEmployee(empId);
  //   setloading(false);
  // } catch (e) {
  //   setloading(false);
  // }
  // }
}

class GetLeaveStatus {
  String keys, values;
  GetLeaveStatus(this.keys, this.values);
}
