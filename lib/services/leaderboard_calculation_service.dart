import 'package:tax_hrm/models/fixeddat.dart';
import 'package:tax_hrm/models/top_hrm_model.dart';

class LeaderboardCalculationService {
  static final LeaderboardCalculationService instance =
      LeaderboardCalculationService._internal();
  LeaderboardCalculationService._internal();

  /// Calculates and applies the complete total hours (Actual Working Hours +
  /// Paid Leave Hours + Paid Holiday Hours) directly using the fields already
  /// provided by the Leaderboard API (HRMTopListReport).
  ///
  /// No extra network calls to Attendance APIs are made.
  List<HrmTopListReport> applyPaidLeaveHours(
    List<HrmTopListReport> records,
    int month,
    int year,
  ) {
    if (records.isEmpty) return records;

    for (final record in records) {
      int shiftMins = 510; // Default 8.5 hours (510 minutes)
      if (allManinEmplyeList.isNotEmpty && record.empId != null) {
        for (final emp in allManinEmplyeList) {
          if (emp.id != null && emp.id == record.empId) {
            if (emp.totalhours != null && emp.totalhours! > 0) {
              // If daily hours is recorded, e.g. 8 or 9 hours
              if (emp.totalhours! <= 24) {
                shiftMins = emp.totalhours! * 60;
              }
            }
            break;
          }
        }
      }

      record.computeEffectiveTotalHours(standardShiftMinutes: shiftMins);
    }

    return records;
  }
}
