import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:tax_hrm/api/employeapi.dart';
import 'package:tax_hrm/api/eventsapi.dart';
import 'package:tax_hrm/api/leavesapi.dart';
import 'package:tax_hrm/models/ai_chat_models.dart';
import 'package:tax_hrm/models/createcguid.dart';
import 'package:tax_hrm/models/employes/getemployes.dart';
import 'package:tax_hrm/models/fixeddat.dart';
import 'package:tax_hrm/models/leaveM/getleavemaster.dart';
import 'package:tax_hrm/models/leavetype/applyleave.dart';
import 'package:tax_hrm/services/ai_chat_service.dart';
import 'package:tax_hrm/utils/basicdata.dart';

/// Single source of truth for AI chat interactions.
///
/// Follows Master Architecture Rules:
/// - Screen -> Controller -> Repository -> Service
/// - Manages active user and company context dynamically
/// - In-memory session message caching for instant UI reload (Rule 2 & 3)
class AiChatRepository {
  final AiChatService _aiService;

  // In-memory session cache mapped by user session key (Rule 2 & Level 1 Cache)
  static final Map<String, List<AiChatMessage>> _sessionMessageCache = {};

  // Memory Cache for employee lists per company (Level 1 Cache)
  static final Map<int, List<Employeelists>> _companyEmployeesCache = {};

  AiChatRepository({AiChatService? aiService})
      : _aiService = aiService ?? AiChatService();

  /// Computes a unique session key based on UserId, Role, and CompanyId.
  static String getCurrentSessionKey() {
    final userId = (curentUser is Map)
        ? (curentUser['Id'] ??
            curentUser['id'] ??
            curentUser['EmpId'] ??
            curentUser['UserName'] ??
            'user')
        : 'user';
    final role = (curentUser is Map && curentUser['Role'] != null)
        ? curentUser['Role'].toString().trim().toLowerCase()
        : (curentUser is Map && curentUser['role'] != null)
            ? curentUser['role'].toString().trim().toLowerCase()
            : 'employee';
    final companyId = (selectedcurentcompany?.companyId != null &&
            selectedcurentcompany!.companyId! > 0)
        ? selectedcurentcompany!.companyId!
        : (curentUser is Map && curentUser['CompanyId'] != null)
            ? curentUser['CompanyId'].toString()
            : '0';
    return '${userId}_${role}_$companyId';
  }

  /// Returns cached messages for instant display without waiting for network.
  List<AiChatMessage> getCachedMessages() {
    final key = getCurrentSessionKey();
    final list = _sessionMessageCache[key] ?? [];
    return List.unmodifiable(list);
  }

  /// Saves a message to the session cache.
  void cacheMessage(AiChatMessage message) {
    final key = getCurrentSessionKey();
    _sessionMessageCache.putIfAbsent(key, () => []);
    _sessionMessageCache[key]!.add(message);
  }

  /// Clears the session cache for the active user session.
  void clearCache() {
    final key = getCurrentSessionKey();
    _sessionMessageCache[key]?.clear();
  }

  /// Clears all session caches across all users (e.g. on logout or app reset)
  static void clearAllSessionCache() {
    _sessionMessageCache.clear();
    _companyEmployeesCache.clear();
  }

  /// Fetches active company employees for the logged-in admin's company only (Rule 2 & 3).
  Future<List<Employeelists>> getCompanyEmployees({bool forceRefresh = false}) async {
    // Only Admin / Sub-admin can fetch company employee list
    final role = (curentUser is Map && curentUser['Role'] != null)
        ? curentUser['Role'].toString().trim().toLowerCase()
        : (curentUser is Map && curentUser['role'] != null)
            ? curentUser['role'].toString().trim().toLowerCase()
            : '';
    final bool isAdmin = role == 'admin' || role == 'sub-admin';
    if (!isAdmin) {
      return [];
    }

    final int currentCompanyId = (selectedcurentcompany?.companyId != null &&
            selectedcurentcompany!.companyId! > 0)
        ? selectedcurentcompany!.companyId!
        : (curentUser is Map && curentUser['CompanyId'] != null)
            ? int.tryParse(curentUser['CompanyId'].toString()) ?? 0
            : 0;

    // Invalidate cache if forced
    if (forceRefresh) {
      _companyEmployeesCache.remove(currentCompanyId);
    }

    if (_companyEmployeesCache.containsKey(currentCompanyId) &&
        _companyEmployeesCache[currentCompanyId]!.isNotEmpty) {
      return _companyEmployeesCache[currentCompanyId]!;
    }

    // 1. Try fresh fetch from API for the logged in company
    try {
      final list = await Employeeclass().emppppapi();
      if (list is List<Employeelists> && list.isNotEmpty) {
        final filtered = _filterActiveCompanyEmployees(list, currentCompanyId);
        if (filtered.isNotEmpty) {
          _companyEmployeesCache[currentCompanyId] = filtered;
          return filtered;
        }
      }
    } catch (e) {
      debugPrint('[AI_CHAT_REPO] Error fetching employees: $e');
    }

    // 2. Fallback to allManinEmplyeList, strictly filtered by current company and active status
    if (allManinEmplyeList.isNotEmpty) {
      final filtered = _filterActiveCompanyEmployees(allManinEmplyeList, currentCompanyId);
      if (filtered.isNotEmpty) {
        _companyEmployeesCache[currentCompanyId] = filtered;
        return filtered;
      }
    }

    return _companyEmployeesCache[currentCompanyId] ?? [];
  }

  /// Filters strictly for active employees of the specified companyId
  List<Employeelists> _filterActiveCompanyEmployees(List<Employeelists> rawList, int companyId) {
    return rawList.where((emp) {
      // 1. Inactive check: do not show inactive or deleted employees
      final bool isInactive = emp.isActive == false ||
          (emp.flag != null && emp.flag!.trim().toUpperCase() == 'D');
      if (isInactive) return false;

      // 2. Company check: must match active logged-in admin's companyId
      if (companyId > 0 && emp.companyId != null && emp.companyId! > 0) {
        if (emp.companyId != companyId) return false;
      }

      // 3. Name validation
      final name = '${emp.firstName ?? ''} ${emp.lastName ?? ''}'.trim();
      return name.isNotEmpty;
    }).toList();
  }

  /// Returns unique display names of active employees in the current company
  Future<List<String>> getEmployeeNames({bool forceRefresh = false}) async {
    final list = await getCompanyEmployees(forceRefresh: forceRefresh);
    final names = <String>[];
    for (final emp in list) {
      final first = (emp.firstName ?? '').trim();
      final last = (emp.lastName ?? '').trim();
      final full = '$first $last'.trim();
      final displayName = full.isNotEmpty ? full : first;
      if (displayName.isNotEmpty && !names.contains(displayName)) {
        names.add(displayName);
      }
    }
    names.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return names;
  }

  /// Sends a user message to the AI webhook with active user profile context.
  Future<AiChatActionResponse> sendUserMessage(String messageText) async {
    // Dynamically retrieve logged-in credentials or fallback safely to defaults
    final String companyName = (selectedcurentcompany?.companyName != null &&
            selectedcurentcompany!.companyName!.trim().isNotEmpty)
        ? selectedcurentcompany!.companyName!
        : (curentUser is Map &&
                curentUser['CompanyName'] != null &&
                curentUser['CompanyName'].toString().trim().isNotEmpty)
            ? curentUser['CompanyName'].toString()
            : 'TAXFILE INFOSOFT PVT LTD(MDB)';

    final int companyId = (selectedcurentcompany?.companyId != null &&
            selectedcurentcompany!.companyId! > 0)
        ? selectedcurentcompany!.companyId!
        : (curentUser is Map && curentUser['CompanyId'] != null)
            ? int.tryParse(curentUser['CompanyId'].toString()) ?? 1092
            : 1092;

    final String custId = (selectedcurentcompany?.custId != null &&
            selectedcurentcompany!.custId!.trim().isNotEmpty)
        ? selectedcurentcompany!.custId!
        : (curentUser is Map &&
                curentUser['CustId'] != null &&
                curentUser['CustId'].toString().trim().isNotEmpty)
            ? curentUser['CustId'].toString()
            : (curentUser is Map &&
                    curentUser['custId'] != null &&
                    curentUser['custId'].toString().trim().isNotEmpty)
                ? curentUser['custId'].toString()
                : 'TAY967';

    final rawUserName = curentUser is Map
        ? (curentUser['UserName'] ??
           curentUser['Username'] ??
           curentUser['userName'] ??
           curentUser['User_Name'] ??
           curentUser['user_name'])
        : null;

    final String currentUserName = (rawUserName != null && rawUserName.toString().trim().isNotEmpty)
        ? rawUserName.toString().trim()
        : '';

    final request = AiChatRequest(
      message: messageText,
      companyName: companyName,
      companyId: companyId,
      custId: custId,
      currentUserName: currentUserName,
    );

    return await _aiService.sendMessage(request);
  }

  List<GetLeaveMaster>? _cachedLeaveTypes;

  /// Fetches company leave types from HRM master list (with memory cache)
  Future<List<GetLeaveMaster>> getCompanyLeaveTypes() async {
    if (_cachedLeaveTypes != null && _cachedLeaveTypes!.isNotEmpty) {
      return _cachedLeaveTypes!;
    }
    try {
      final list = await LeaveMasterApiService().getLeaveMlist();
      if (list is List<GetLeaveMaster>) {
        _cachedLeaveTypes = list;
        return list;
      }
    } catch (e) {
      debugPrint('[AI_CHAT_REPO] Error fetching leave types: $e');
    }
    return _cachedLeaveTypes ?? [];
  }

  /// Directly submits a leave request to the HRM CreateEmpLeave API.
  Future<LeaveApply> submitDirectLeave({
    required AiChatActionResponse action,
    String? selectedLeaveTypeName,
    String? customReason,
  }) async {
    final startTime = DateTime.now();

    // 1. Fetch Company Leave Types from master list (cached)
    final leaveTypeList = await getCompanyLeaveTypes();

    // 2. Resolve Leave Type
    GetLeaveMaster? matchedType;
    final candidateName =
        (selectedLeaveTypeName ?? action.leaveType ?? '').trim();
    if (candidateName.isNotEmpty && leaveTypeList.isNotEmpty) {
      final query = candidateName.toLowerCase();
      try {
        matchedType = leaveTypeList.firstWhere(
          (t) =>
              (t.leaveTypeFName ?? '').toLowerCase() == query ||
              (t.leaveTypeFName ?? '').toLowerCase().contains(query),
        );
      } catch (_) {}
    }
    // Fallback if not matched by name
    if (matchedType == null && leaveTypeList.isNotEmpty) {
      matchedType = leaveTypeList.first;
    }

    int empId = (curentUser is Map && curentUser['Id'] != null)
        ? int.tryParse(curentUser['Id'].toString()) ?? 0
        : 0;

    final bool isAdmin = curentUser is Map &&
        (curentUser['Role']?.toString().toLowerCase() == 'admin' ||
         curentUser['Role']?.toString().toLowerCase() == 'sub-admin' ||
         curentUser['role']?.toString().toLowerCase() == 'admin' ||
         curentUser['role']?.toString().toLowerCase() == 'sub-admin');

    // If Admin is submitting leave for a specific employee, resolve their EmpId
    if (isAdmin && (action.employeeName != null || action.empId != null)) {
      if (action.empId != null && action.empId! > 0) {
        empId = action.empId!;
      } else if (action.employeeName != null && action.employeeName!.trim().isNotEmpty) {
        final targetName = action.employeeName!.trim().toLowerCase();
        final employees = await getCompanyEmployees();
        for (final e in employees) {
          final first = (e.firstName ?? '').trim().toLowerCase();
          final last = (e.lastName ?? '').trim().toLowerCase();
          final full = '$first $last'.trim();
          if (first == targetName || full == targetName || full.contains(targetName)) {
            if (e.id != null && e.id! > 0) {
              empId = e.id!;
              break;
            }
          }
        }
      }
    }

    final double duration =
        action.leaveDuration ?? (action.isHalfDay ? 0.5 : 1.0);
    final String startDate =
        (action.startDate != null && action.startDate!.trim().isNotEmpty)
            ? action.startDate!.trim()
            : DateFormat('yyyy-MM-dd').format(DateTime.now());
    final String endDate =
        (action.endDate != null && action.endDate!.trim().isNotEmpty)
            ? action.endDate!.trim()
            : startDate;
    final String dayType =
        action.dayType ?? (action.isHalfDay ? 'Second Half' : 'Full Day');

    // Reason is REQUIRED. Never pass static placeholder text.
    final String reason =
        (customReason != null && customReason.trim().isNotEmpty)
            ? customReason.trim()
            : (action.reason != null && action.reason!.trim().isNotEmpty)
                ? action.reason!.trim()
                : '';

    if (reason.isEmpty) {
      throw Exception('Reason is required to apply leave. Please provide a reason.');
    }

    final String leaveStatus = isAdmin ? 'A' : 'P';
    final String guid = generateCustomUuid();

    // 3. Print Leave Create Request Payload
    final bodyPayload = {
      "Flag": "A",
      "EmpLeave": {
        "EmpId": empId,
        "CompanyId":
            '${selectedcurentcompany?.companyId ?? curentUser?['CompanyId'] ?? 0}',
        "LeaveTypeId": matchedType?.leaveTypeId ?? 0,
        "LeaveTypeCguid": matchedType?.cguid ?? '',
        "LeaveDuration": duration,
        "LeaveDays": duration,
        "FromDate": startDate,
        "ToDate": endDate,
        "LeaveYear": DateTime.now().year,
        "Remarks": reason,
        "Cguid": guid,
        "ApproveStatus": leaveStatus,
        "DayType": dayType,
      },
    };

    AiChatService.printFullBlock(
      '🚀 [DIRECT LEAVE CREATE API REQUEST] POST ${apibaseurl}api/HRM/CreateEmpLeave',
      'PAYLOAD:\n${AiChatService.formatJson(bodyPayload)}',
    );

    // 4. Call Leave API
    final LeaveApply result = await LeaveMasterApiService().applyLeave(
      setEmployeId: empId,
      leaveTypeCguids: matchedType?.cguid ?? '',
      fromdate: startDate,
      leaveTypeid: matchedType?.leaveTypeId ?? 0,
      leaveYears: DateTime.now().year,
      leavedec: duration,
      remarks: reason,
      sendCguid: guid,
      todate: endDate,
      leaveStatusSet: leaveStatus,
      dayType: dayType,
    );

    final durationMs = DateTime.now().difference(startTime).inMilliseconds;

    // 5. Print Leave Create Response
    AiChatService.printFullBlock(
      '📥 [DIRECT LEAVE CREATE API RESPONSE] Status: ${result.success == true ? "SUCCESS (200)" : "FAILED"} | Duration: ${durationMs}ms',
      'FULL RESPONSE BODY:\n${AiChatService.formatJson(result.toJson())}',
    );

    // 6. Push Notification if success
    if (result.success == true) {
      try {
        final bool isAdmin = curentUser is Map && curentUser['Role'] == 'Admin';
        final String custIdBase = (curentUser is Map)
            ? curentUser['CustId']?.toString() ??
                curentUser['custid']?.toString() ??
                ''
            : '';
        final String companyId =
            selectedcurentcompany?.companyId?.toString() ?? '';

        final String fName = (action.employeeName != null && action.employeeName!.trim().isNotEmpty)
            ? action.employeeName!.trim()
            : (curentUser?['FirstName']?.toString() ?? '');
        final String lName = (action.employeeName != null && action.employeeName!.trim().isNotEmpty)
            ? ''
            : (curentUser?['LastName']?.toString() ?? '');
        final String userName = '$fName $lName'.trim().toUpperCase();

        final String targetTopic = isAdmin
            ? '${custIdBase}_${companyId}_$empId'
            : 'ALL_ADMIN_${custIdBase}_$companyId';

        final String fullCompanyName =
            selectedcurentcompany?.companyName?.toString() ?? 'COMPANY';
        final String titleName =
            isAdmin ? 'USER $userName' : fullCompanyName.trim().split(' ').first;

        await EventsApiClass().sendPushNotification(
          title: '$userName Leave Applied',
          description:
              '$userName leave request ($dayType) from $startDate to $endDate has been submitted.',
          topicOverride: targetTopic,
          custIdOverride: targetTopic,
          topicTitleOverride: titleName,
        );
      } catch (_) {}
    }

    return result;
  }
}
