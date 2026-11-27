// ignore_for_file: prefer_collection_literals

import 'dart:convert';

List<HrmTopListReport> hrmTopListReportFromJson(String str) =>
    List<HrmTopListReport>.from(
      json.decode(str).map((x) => HrmTopListReport.fromJson(x)),
    );

String hrmTopListReportToJson(List<HrmTopListReport> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class HrmTopListReport {
  int? empId;
  String? empName;
  int? totalDays;
  int? totalOfficeMinutes;
  String? totalOfficeHours;
  int? totalBreakMinutes;
  String? totalBreakHours;
  int? actualWorkingMinutes;
  String? actualWorkingHours;
  num? paidLeaveDays;
  int? paidLeaveMinutes;
  String? paidLeaveHours;
  num? paidHolidayDays;
  int? paidHolidayMinutes;
  String? paidHolidayHours;
  int? netWorkingMinutes;
  String? netWorkingHours;

  HrmTopListReport({
    this.empId,
    this.empName,
    this.totalDays,
    this.totalOfficeMinutes,
    this.totalOfficeHours,
    this.totalBreakMinutes,
    this.totalBreakHours,
    this.actualWorkingMinutes,
    this.actualWorkingHours,
    this.paidLeaveDays,
    this.paidLeaveMinutes,
    this.paidLeaveHours,
    this.paidHolidayDays,
    this.paidHolidayMinutes,
    this.paidHolidayHours,
    this.netWorkingMinutes,
    this.netWorkingHours,
  });

  HrmTopListReport.fromJson(Map<String, dynamic> json) {
    empId = json['EmpId'];
    empName = json['EmpName'];
    totalDays = json['TotalDays'];
    totalOfficeMinutes = json['TotalOfficeMinutes'];
    totalOfficeHours = json['TotalOfficeHours'];
    totalBreakMinutes = json['TotalBreakMinutes'];
    totalBreakHours = json['TotalBreakHours'];
    actualWorkingMinutes = json['ActualWorkingMinutes'];
    actualWorkingHours = json['ActualWorkingHours'];
    paidLeaveDays = json['PaidLeaveDays'] ?? json['TotalPaidLeave'] ?? json['PL'];
    paidLeaveMinutes = json['PaidLeaveMinutes'] ?? json['PLMinutes'];
    paidLeaveHours = json['PaidLeaveHours'] ?? json['PLHour'] ?? json['PLHours'];
    paidHolidayDays = json['PaidHolidayDays'] ?? json['TotalHolidays'];
    paidHolidayMinutes = json['PaidHolidayMinutes'] ?? json['HolidayMinutes'];
    paidHolidayHours = json['PaidHolidayHours'] ?? json['HolidayHours'];
    netWorkingMinutes = json['NetWorkingMinutes'];
    netWorkingHours = json['NetWorkingHours'];

    computeEffectiveTotalHours();
  }

  /// Computes the complete total working hours including Actual Working Hours,
  /// Paid Leave Hours, and Paid Holiday Hours directly from the leaderboard API fields.
  void computeEffectiveTotalHours({int standardShiftMinutes = 510}) {
    // 1. Base punch/office minutes (from ActualWorkingMinutes or TotalOffice - TotalBreak)
    int baseMinutes = actualWorkingMinutes ?? 0;
    if (baseMinutes == 0 && totalOfficeMinutes != null) {
      final off = totalOfficeMinutes ?? 0;
      final brk = totalBreakMinutes ?? 0;
      baseMinutes = off > brk ? off - brk : 0;
    }
    if (baseMinutes == 0 &&
        netWorkingMinutes != null &&
        (paidHolidayMinutes ?? 0) == 0 &&
        (paidLeaveMinutes ?? 0) == 0) {
      baseMinutes = netWorkingMinutes ?? 0;
    }

    // 2. Paid Leave minutes
    int plMins = 0;
    if (paidLeaveMinutes != null && paidLeaveMinutes! > 0) {
      plMins = paidLeaveMinutes!;
    } else if (paidLeaveDays != null && paidLeaveDays! > 0) {
      plMins = (paidLeaveDays!.toDouble() * standardShiftMinutes).toInt();
    }

    // 3. Paid Holiday minutes
    int holMins = 0;
    if (paidHolidayMinutes != null && paidHolidayMinutes! > 0) {
      holMins = paidHolidayMinutes!;
    } else if (paidHolidayDays != null &&
        paidHolidayDays! > 0 &&
        (baseMinutes > 0 || (totalDays ?? 0) > 0)) {
      holMins = (paidHolidayDays!.toDouble() * standardShiftMinutes).toInt();
    }

    // 4. Combined total working minutes
    final int totalMins = baseMinutes + plMins + holMins;

    // Update netWorkingMinutes & netWorkingHours to reflect the full total
    if (totalMins > 0 || (totalDays ?? 0) > 0) {
      netWorkingMinutes = totalMins;
      final h = totalMins ~/ 60;
      final m = totalMins % 60;
      netWorkingHours = '${h}h ${m}m';
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['EmpId'] = empId;
    data['EmpName'] = empName;
    data['TotalDays'] = totalDays;
    data['TotalOfficeMinutes'] = totalOfficeMinutes;
    data['TotalOfficeHours'] = totalOfficeHours;
    data['TotalBreakMinutes'] = totalBreakMinutes;
    data['TotalBreakHours'] = totalBreakHours;
    data['ActualWorkingMinutes'] = actualWorkingMinutes;
    data['ActualWorkingHours'] = actualWorkingHours;
    data['PaidLeaveDays'] = paidLeaveDays;
    data['PaidLeaveMinutes'] = paidLeaveMinutes;
    data['PaidLeaveHours'] = paidLeaveHours;
    data['PaidHolidayDays'] = paidHolidayDays;
    data['PaidHolidayMinutes'] = paidHolidayMinutes;
    data['PaidHolidayHours'] = paidHolidayHours;
    data['NetWorkingMinutes'] = netWorkingMinutes;
    data['NetWorkingHours'] = netWorkingHours;
    return data;
  }
}
