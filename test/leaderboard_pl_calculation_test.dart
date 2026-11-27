import 'package:flutter_test/flutter_test.dart';
import 'package:tax_hrm/models/top_hrm_model.dart';
import 'package:tax_hrm/services/leaderboard_calculation_service.dart';

void main() {
  group('Leaderboard Complete Hours & Holiday Calculation Tests', () {
    test('Umang Dudakiya object from HRMTopListReport computes exactly 84h 28m matching Attendance screen', () {
      final json = {
        "EmpId": 391938,
        "EmpName": "UMANG DUDAKIYA",
        "TotalDays": 6,
        "TotalOfficeMinutes": 2669,
        "TotalOfficeHours": "44h 29m",
        "TotalBreakMinutes": 151,
        "TotalBreakHours": "2h 31m",
        "ActualWorkingMinutes": 2518,
        "ActualWorkingHours": "41h 58m",
        "PaidLeaveDays": 0,
        "PaidLeaveMinutes": 0,
        "PaidLeaveHours": "0h 0m",
        "PaidHolidayDays": 5,
        "PaidHolidayMinutes": 0,
        "PaidHolidayHours": "0h 0m",
        "NetWorkingMinutes": 2518,
        "NetWorkingHours": "41h 58m",
      };

      final report = HrmTopListReport.fromJson(json);

      // ActualWorkingMinutes: 2518 (41h 58m)
      // 5 PaidHolidayDays * 510 mins = 2550 mins (42h 30m)
      // Total = 2518 + 2550 = 5068 minutes (84h 28m)
      expect(report.empId, 391938);
      expect(report.empName, "UMANG DUDAKIYA");
      expect(report.actualWorkingMinutes, 2518);
      expect(report.paidHolidayDays, 5);
      expect(report.netWorkingMinutes, 5068);
      expect(report.netWorkingHours, "84h 28m");
    });

    test('Bhadresh Gohil object where backend already computed holiday is preserved without double counting', () {
      final json = {
        "EmpId": 317,
        "EmpName": "BHADRESH GOHIL",
        "TotalDays": 10,
        "TotalOfficeMinutes": 4955,
        "TotalOfficeHours": "82h 35m",
        "TotalBreakMinutes": 120,
        "TotalBreakHours": "2h 0m",
        "ActualWorkingMinutes": 4835,
        "ActualWorkingHours": "80h 35m",
        "PaidLeaveDays": 0,
        "PaidLeaveMinutes": 0,
        "PaidLeaveHours": "0h 0m",
        "PaidHolidayDays": 5,
        "PaidHolidayMinutes": 3000,
        "PaidHolidayHours": "50h 0m",
        "NetWorkingMinutes": 7835,
        "NetWorkingHours": "130h 35m",
      };

      final report = HrmTopListReport.fromJson(json);
      // Actual 4835 + Holiday 3000 = 7835 mins (130h 35m)
      expect(report.netWorkingMinutes, 7835);
      expect(report.netWorkingHours, "130h 35m");
    });

    test('Employee with Paid Leave adds PL duration correctly', () {
      final json = {
        "EmpId": 200,
        "EmpName": "TEST EMPLOYEE",
        "TotalDays": 10,
        "ActualWorkingMinutes": 4000,
        "PaidLeaveDays": 2,
        "PaidLeaveMinutes": 0,
        "PaidHolidayDays": 0,
        "PaidHolidayMinutes": 0,
      };

      final report = HrmTopListReport.fromJson(json);
      // 4000 + (2 * 510 = 1020) = 5020 mins (83h 40m)
      expect(report.netWorkingMinutes, 5020);
      expect(report.netWorkingHours, "83h 40m");
    });

    test('LeaderboardCalculationService processes list synchronously with 0 extra API calls', () {
      final records = [
        HrmTopListReport.fromJson({
          "EmpId": 391938,
          "EmpName": "UMANG DUDAKIYA",
          "ActualWorkingMinutes": 2518,
          "PaidHolidayDays": 5,
          "PaidHolidayMinutes": 0,
        }),
      ];

      final processed = LeaderboardCalculationService.instance
          .applyPaidLeaveHours(records, 11, 2026);

      expect(processed.first.netWorkingMinutes, 5068);
      expect(processed.first.netWorkingHours, "84h 28m");
    });
  });
}
