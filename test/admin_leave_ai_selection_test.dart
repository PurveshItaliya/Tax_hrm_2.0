import 'package:flutter_test/flutter_test.dart';
import 'package:tax_hrm/models/ai_chat_models.dart';
import 'package:tax_hrm/models/employes/getemployes.dart';

void main() {
  group('Admin Leave AI Selection & Prefill Tests', () {
    test('AiChatActionResponse parses Admin Leave Request with employee details and generates correct leaveDataMap', () {
      final json = {
        "success": true,
        "action": "CONFIRM_LEAVE_REQUEST",
        "employeeName": "Dev Patel",
        "empId": 42,
        "leaveType": "Paid Leave",
        "startDate": "2026-11-20",
        "endDate": "2026-11-21",
        "leaveDuration": 2.0,
        "dayType": "Full Day",
        "reason": "Family function",
      };

      final response = AiChatActionResponse.fromJson(json);

      expect(response.employeeName, "Dev Patel");
      expect(response.empId, 42);
      expect(response.leaveType, "Paid Leave");
      expect(response.leaveDuration, 2.0);

      final map = response.toLeaveDataMap();
      expect(map['empId'], 42);
      expect(map['employeeName'], "Dev Patel");
      expect(map['fromDate'], "2026-11-20");
      expect(map['toDate'], "2026-11-21");
      expect(map['remarks'], "Family function");
      expect(map['approveStatus'], "A");
    });

    test('Employeelists equality and hashCode are based on id', () {
      final emp1 = Employeelists()
        ..id = 42
        ..firstName = 'Dev'
        ..lastName = 'Patel';

      final emp2 = Employeelists()
        ..id = 42
        ..firstName = 'Dev'
        ..lastName = 'Patel';

      final emp3 = Employeelists()
        ..id = 99
        ..firstName = 'Rahul'
        ..lastName = 'Sharma';

      expect(emp1 == emp2, true);
      expect(emp1.hashCode, emp2.hashCode);
      expect(emp1 == emp3, false);
    });

    test('Employee matching logic finds by id and by full/first name', () {
      final list = [
        Employeelists()
          ..id = 10
          ..firstName = 'Umang'
          ..lastName = 'Dudakiya',
        Employeelists()
          ..id = 15
          ..firstName = 'Dev'
          ..lastName = 'Patel',
      ];

      // Match by ID
      final byId = list.firstWhere((e) => e.id == 15);
      expect(byId.firstName, 'Dev');

      // Match by Name (case insensitive)
      const target = 'dev';
      final byName = list.firstWhere((e) {
        final first = (e.firstName ?? '').trim().toLowerCase();
        final last = (e.lastName ?? '').trim().toLowerCase();
        final full = '$first $last'.trim();
        return full == target || first == target || full.contains(target);
      });
      expect(byName.id, 15);
    });

    test('AiEmployeeSummaryItem.displaySummary cleans zero duration holiday/leave strings', () {
      const itemWithZeroHolidays = AiEmployeeSummaryItem(
        name: 'YUG KUNJADIYA',
        summary: '26 present, 1 absent; Paid holiday: 0 hours 0 minutes; Paid leave: 0 hours 0 minutes.',
      );
      expect(itemWithZeroHolidays.displaySummary, '26 present, 1 absent');

      const itemWithActualHoliday = AiEmployeeSummaryItem(
        name: 'DEV PATEL',
        summary: '24 present, 2 absent; Paid holiday: 8 hours 30 minutes; Paid leave: 0 hours 0 minutes.',
      );
      expect(itemWithActualHoliday.displaySummary, contains('Paid holiday: 8 hours 30 minutes'));
      expect(itemWithActualHoliday.displaySummary, isNot(contains('Paid leave: 0')));
    });

    test('AiChatActionResponse parses Total Summary and single User-Wise Summary properly', () {
      final json = {
        "totalSummary": "All 18 employees are present today (18 Nov 2026).",
        "employees": [
          {
            "name": "Dev Patel",
            "summary": "1 present, 0 absent",
          }
        ]
      };

      final response = AiChatActionResponse.fromJson(json);
      expect(response.totalSummary, "All 18 employees are present today (18 Nov 2026).");
      expect(response.employees.length, 1);
      expect(response.employees.first.name, "Dev Patel");
      expect(response.employees.first.displaySummary, "1 present, 0 absent");
      expect(response.cardTitle, "Dev Patel (Present)");
    });
  });
}
