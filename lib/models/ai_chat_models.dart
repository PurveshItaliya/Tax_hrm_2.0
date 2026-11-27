import 'dart:convert';
import 'package:tax_hrm/utils/basicdata.dart';

/// Represents the payload sent to the AI webhook endpoint.
class AiChatRequest {
  final String message;
  final String companyName;
  final int companyId;
  final String custId;
  final String currentUserName;

  const AiChatRequest({
    required this.message,
    required this.companyName,
    required this.companyId,
    required this.custId,
    required this.currentUserName,
  });

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'companyName': companyName,
      'companyId': companyId,
      'custId': custId,
      'currentUserName': currentUserName,
    };
  }

  String toJsonString() => jsonEncode(toJson());
}

/// Represents an employee's attendance/leave summary returned by the admin chat assistant.
class AiEmployeeSummaryItem {
  final String name;
  final String? image;
  final String summary;

  const AiEmployeeSummaryItem({
    required this.name,
    this.image,
    required this.summary,
  });

  factory AiEmployeeSummaryItem.fromJson(dynamic jsonInput) {
    if (jsonInput is Map) {
      final empName = jsonInput['name']?.toString() ??
          jsonInput['employeeName']?.toString() ??
          jsonInput['empName']?.toString() ??
          jsonInput['employee']?.toString() ??
          jsonInput['userName']?.toString() ??
          '';

      final empSummary = jsonInput['summary']?.toString() ??
          jsonInput['status']?.toString() ??
          jsonInput['attendance']?.toString() ??
          '';

      final rawImage = jsonInput['image']?.toString();
      final cleanImage = (rawImage != null && rawImage.trim().isNotEmpty)
          ? rawImage.replaceAll(RegExp(r'[\r\n\s]+'), '')
          : null;

      return AiEmployeeSummaryItem(
        name: empName,
        image: cleanImage,
        summary: empSummary,
      );
    }
    return AiEmployeeSummaryItem(
      name: '',
      summary: jsonInput?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'image': image,
    'summary': summary,
  };

  /// Parses present count from summary string (e.g. "26 present, 1 absent..." or "1 present, 0 absent...")
  String? get presentCount {
    final match = RegExp(r'(\d+)\s+present', caseSensitive: false).firstMatch(summary);
    if (match != null) return match.group(1);
    if (summary.toLowerCase().contains('present') && !summary.toLowerCase().contains('0 present')) {
      return '1';
    }
    return null;
  }

  /// Parses absent count from summary string
  String? get absentCount {
    final match = RegExp(r'(\d+)\s+absent', caseSensitive: false).firstMatch(summary);
    if (match != null) return match.group(1);
    if (summary.toLowerCase().contains('absent') && !summary.toLowerCase().contains('0 absent')) {
      return '1';
    }
    return null;
  }

  /// True if employee has 1+ present marks and 0 absent marks
  bool get isFullPresent {
    final p = int.tryParse(presentCount ?? '0') ?? 0;
    final a = int.tryParse(absentCount ?? '0') ?? 0;
    return p > 0 && a == 0;
  }

  /// True if employee has 0 present marks and 1+ absent marks
  bool get isFullAbsent {
    final p = int.tryParse(presentCount ?? '0') ?? 0;
    final a = int.tryParse(absentCount ?? '0') ?? 0;
    return p == 0 && a > 0;
  }

  /// Parses paid holiday info
  String? get holidayInfo {
    final match = RegExp(r'Paid holiday:\s*([^;]+)', caseSensitive: false).firstMatch(summary);
    return match?.group(1)?.trim();
  }

  /// Parses paid leave info
  String? get paidLeaveInfo {
    final match = RegExp(r'Paid leave:\s*([^;.]+)', caseSensitive: false).firstMatch(summary);
    return match?.group(1)?.trim();
  }

  /// Formatted clean summary string for the employee, stripping empty 0h 0m placeholders
  String get displaySummary {
    if (summary.trim().isEmpty) {
      if (isFullPresent) return 'Present';
      if (isFullAbsent) return 'Absent';
      return '';
    }
    var cleaned = summary.trim();
    // Clean out zero-duration placeholders
    cleaned = cleaned.replaceAll(
      RegExp(r';?\s*Paid holiday:\s*0\s*(hours?|hrs?)?\s*0\s*(minutes?|mins?)?\.?', caseSensitive: false),
      '',
    );
    cleaned = cleaned.replaceAll(
      RegExp(r';?\s*Paid leave:\s*0\s*(hours?|hrs?)?\s*0\s*(minutes?|mins?)?\.?', caseSensitive: false),
      '',
    );
    cleaned = cleaned.replaceAll(RegExp(r';\s*$'), '').trim();
    cleaned = cleaned.replaceAll(RegExp(r'^[;,]\s*'), '').trim();
    return cleaned.isNotEmpty ? cleaned : summary.trim();
  }

  /// Safely resolves full image URL from relative path, filename, or absolute URL.
  String? get resolvedImageUrl {
    if (image == null) return null;
    var raw = image!.replaceAll(RegExp(r'[\r\n\s]+'), '');
    if (raw.isEmpty || raw.toLowerCase() == 'null' || raw.toLowerCase() == 'undefined') {
      return null;
    }
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      final uri = Uri.tryParse(raw);
      if (uri != null && uri.hasScheme && (uri.host.isNotEmpty || uri.hasAuthority)) {
        return raw;
      }
      return null;
    }

    // Strip leading slashes
    raw = raw.replaceFirst(RegExp(r'^/+'), '');
    if (raw.isEmpty) return null;

    final base = apibaseurl.endsWith('/') ? apibaseurl : '$apibaseurl/';
    if (raw.startsWith('UploadFiles/') || raw.startsWith('HRM/Uploads/')) {
      return '$base$raw';
    }
    return '${base}UploadFiles/Emp/$raw';
  }
}

/// Represents token usage metrics returned by the LLM
class AiTokenUsage {
  final int inputTokens;
  final int outputTokens;
  final int totalTokens;

  const AiTokenUsage({
    this.inputTokens = 0,
    this.outputTokens = 0,
    this.totalTokens = 0,
  });

  factory AiTokenUsage.fromJson(dynamic jsonInput) {
    if (jsonInput is Map) {
      return AiTokenUsage(
        inputTokens: (jsonInput['inputTokens'] as num?)?.toInt() ?? 0,
        outputTokens: (jsonInput['outputTokens'] as num?)?.toInt() ?? 0,
        totalTokens: (jsonInput['totalTokens'] as num?)?.toInt() ?? 0,
      );
    }
    return const AiTokenUsage();
  }

  Map<String, dynamic> toJson() => {
    'inputTokens': inputTokens,
    'outputTokens': outputTokens,
    'totalTokens': totalTokens,
  };
}

/// Represents the structured response returned by the AI webhook.
class AiChatActionResponse {
  final bool success;
  final String? action;
  final String? intent;
  final String? route;
  final bool requiresConfirmation;
  final bool readyToSubmit;
  final String? leaveType;
  final String? startDate;
  final String? endDate;
  final double? leaveDuration;
  final String? dayType;
  final String? reason;
  final List<String> missingFields;
  final String message;
  final Map<String, dynamic> rawJson;
  final bool isSubmitted;
  final String? employeeName;
  final int? empId;
  final List<AiEmployeeSummaryItem> employees;
  final String? totalSummary;
  final AiTokenUsage? tokenUsage;

  const AiChatActionResponse({
    this.success = true,
    this.action,
    this.intent,
    this.route,
    this.requiresConfirmation = false,
    this.readyToSubmit = false,
    this.leaveType,
    this.startDate,
    this.endDate,
    this.leaveDuration,
    this.dayType,
    this.reason,
    this.missingFields = const [],
    this.message = '',
    this.rawJson = const {},
    this.isSubmitted = false,
    this.employeeName,
    this.empId,
    this.employees = const [],
    this.totalSummary,
    this.tokenUsage,
  });

  AiChatActionResponse copyWith({
    bool? success,
    String? action,
    String? intent,
    String? route,
    bool? requiresConfirmation,
    bool? readyToSubmit,
    String? leaveType,
    String? startDate,
    String? endDate,
    double? leaveDuration,
    String? dayType,
    String? reason,
    List<String>? missingFields,
    String? message,
    Map<String, dynamic>? rawJson,
    bool? isSubmitted,
    String? employeeName,
    int? empId,
    List<AiEmployeeSummaryItem>? employees,
    String? totalSummary,
    AiTokenUsage? tokenUsage,
  }) {
    return AiChatActionResponse(
      success: success ?? this.success,
      action: action ?? this.action,
      intent: intent ?? this.intent,
      route: route ?? this.route,
      requiresConfirmation: requiresConfirmation ?? this.requiresConfirmation,
      readyToSubmit: readyToSubmit ?? this.readyToSubmit,
      leaveType: leaveType ?? this.leaveType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      leaveDuration: leaveDuration ?? this.leaveDuration,
      dayType: dayType ?? this.dayType,
      reason: reason ?? this.reason,
      missingFields: missingFields ?? this.missingFields,
      message: message ?? this.message,
      rawJson: rawJson ?? this.rawJson,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      employeeName: employeeName ?? this.employeeName,
      empId: empId ?? this.empId,
      employees: employees ?? this.employees,
      totalSummary: totalSummary ?? this.totalSummary,
      tokenUsage: tokenUsage ?? this.tokenUsage,
    );
  }

  /// True if this response is a Leave Confirmation / Leave Request action card.
  bool get isLeaveConfirmation {
    final act = (action ?? '').toUpperCase();
    return act == 'CONFIRM_LEAVE_REQUEST' ||
        act.contains('LEAVE') ||
        requiresConfirmation;
  }

  /// Formatted date range: if start == end (e.g. "16 Nov 2026 to 16 Nov 2026"), returns "16 Nov 2026".
  /// Otherwise returns "1 Oct 2026 - 31 Oct 2026".
  String? get formattedDateRange {
    final raw = dateRange;
    if (raw == null) return null;
    final parts = raw.split(RegExp(r'\s+to\s+|\s*-\s*', caseSensitive: false));
    if (parts.length == 2 && parts[0].trim().toLowerCase() == parts[1].trim().toLowerCase()) {
      return parts[0].trim();
    }
    if (parts.length == 2) {
      return '${parts[0].trim()} - ${parts[1].trim()}';
    }
    return raw;
  }

  /// Smart card title based on the summary context:
  /// e.g. "Absent Employees", "Present Employees", or "Attendance Summary"
  String get cardTitle {
    if (employees.length == 1 && employees.first.name.trim().isNotEmpty) {
      if (totalAbsentCount > 0 && totalPresentCount == 0) {
        return '${employees.first.name} (Absent)';
      }
      if (totalPresentCount > 0 && totalAbsentCount == 0) {
        return '${employees.first.name} (Present)';
      }
      return '${employees.first.name} - Summary';
    }
    if (totalSummary != null) {
      final s = totalSummary!.toLowerCase();
      if (s.contains('absent employee') || s.startsWith('absent')) {
        return 'Absent Employees';
      }
      if (s.contains('present employee') || s.startsWith('present')) {
        return 'Present Employees';
      }
    }
    if (employees.isNotEmpty) {
      if (totalAbsentCount > 0 && totalPresentCount == 0) {
        return 'Absent Employees';
      }
      if (totalPresentCount > 0 && totalAbsentCount == 0) {
        return 'Present Employees';
      }
    }
    return 'Attendance Summary';
  }

  /// Extracts date range from totalSummary if present (e.g. "(1 Oct 2026 to 31 Oct 2026)")
  String? get dateRange {
    if (totalSummary == null) return null;
    final match = RegExp(r'\(([^)]*\d{4}[^)]*)\)').firstMatch(totalSummary!);
    if (match != null) {
      return match.group(1)?.trim();
    }
    final dateMatch = RegExp(r'(\d{1,2}\s+[A-Za-z]+\s+\d{4}\s+to\s+\d{1,2}\s+[A-Za-z]+\s+\d{4})').firstMatch(totalSummary!);
    if (dateMatch != null) {
      return dateMatch.group(1)?.trim();
    }
    return null;
  }

  /// Total count of present employees / days across all employees in this summary
  int get totalPresentCount {
    int total = 0;
    for (final emp in employees) {
      final p = int.tryParse(emp.presentCount ?? '');
      if (p != null) total += p;
    }
    return total;
  }

  /// Total count of absent employees / days across all employees in this summary
  int get totalAbsentCount {
    int total = 0;
    for (final emp in employees) {
      final a = int.tryParse(emp.absentCount ?? '');
      if (a != null) total += a;
    }
    return total;
  }

  /// Computed summary string that is always informative, even when API didn't include totalSummary
  String get computedSummary {
    if (totalSummary != null && totalSummary!.trim().isNotEmpty) {
      return totalSummary!.trim();
    }
    if (employees.isNotEmpty) {
      final p = totalPresentCount;
      final a = totalAbsentCount;
      if (p > 0 && a == 0) {
        return 'All ${employees.length} employee${employees.length > 1 ? 's' : ''} are present today.';
      } else if (p == 0 && a > 0) {
        return 'All ${employees.length} employee${employees.length > 1 ? 's' : ''} are absent today.';
      } else if (p > 0 || a > 0) {
        return '${employees.length} Employees: $p Present, $a Absent';
      }
      return 'Found ${employees.length} employee${employees.length > 1 ? 's' : ''}.';
    }
    if (message.trim().isNotEmpty) return message.trim();
    return 'Summary not available.';
  }

  /// True if this response contains employee attendance summaries.
  bool get hasEmployeeSummaries =>
      employees.isNotEmpty || (totalSummary != null && totalSummary!.trim().isNotEmpty);

  /// Display text for chat bubble: message > totalSummary > computedSummary > default
  String get displayMessage {
    if (message.trim().isNotEmpty) return message;
    if (totalSummary != null && totalSummary!.trim().isNotEmpty) return totalSummary!;
    if (employees.isNotEmpty) return computedSummary;
    if (success) return 'Request processed successfully.';
    return 'Sorry, I encountered an issue processing your request.';
  }

  /// True if there are required fields missing from the leave prompt.
  bool get hasMissingFields => missingFields.isNotEmpty;

  /// True if the duration represents a half day.
  bool get isHalfDay =>
      (leaveDuration != null && leaveDuration! > 0 && leaveDuration! < 1.0) ||
      (dayType != null &&
          (dayType!.toLowerCase().contains('half') ||
              dayType!.toLowerCase().contains('1st') ||
              dayType!.toLowerCase().contains('2nd')));

  /// Converts this AI leave confirmation response into a Map compatible with ApplyLeavePage.
  Map<String, dynamic> toLeaveDataMap() {
    return {
      'cguid': null,
      'empLeaveId': 0,
      'empId': empId ?? 0,
      'employeeName': employeeName ?? '',
      'fromDate': startDate ?? '',
      'toDate': endDate ?? (startDate ?? ''),
      'dayType': dayType ?? (isHalfDay ? 'Second Half' : 'Full Day'),
      'leaveDuration': leaveDuration ?? (isHalfDay ? 0.5 : 1.0),
      'leaveTypeFName': leaveType ?? '',
      'leaveType': leaveType ?? '',
      'remarks': reason ?? '',
      'reason': reason ?? '',
      'approveStatus': 'A',
    };
  }

  factory AiChatActionResponse.fromJson(dynamic jsonInput) {
    if (jsonInput == null) return const AiChatActionResponse();

    Map<String, dynamic> json = {};
    if (jsonInput is String) {
      final clean = jsonInput.replaceAll('\uFEFF', '').trim();
      if (clean.isEmpty) return const AiChatActionResponse();
      try {
        final decoded = jsonDecode(clean);
        return AiChatActionResponse.fromJson(decoded);
      } catch (_) {
        return AiChatActionResponse(message: clean);
      }
    } else if (jsonInput is List) {
      if (jsonInput.isEmpty) return const AiChatActionResponse();
      // If list of employee maps: [ {"name": "ADITYA", ...}, ... ]
      if (jsonInput.every((e) => e is Map && (e.containsKey('name') || e.containsKey('employeeName') || e.containsKey('empName')))) {
        json = {'employees': jsonInput};
      } else if (jsonInput.first is Map) {
        final firstMap = Map<String, dynamic>.from(jsonInput.first as Map);
        if (firstMap.containsKey('employees') || firstMap.containsKey('response') || firstMap.containsKey('message') || firstMap.containsKey('action')) {
          json = firstMap;
        } else {
          json = {'employees': jsonInput};
        }
      } else {
        return AiChatActionResponse(message: jsonInput.join('\n'));
      }
    } else if (jsonInput is Map) {
      json = Map<String, dynamic>.from(jsonInput);
      // Unwrap nested wrapper maps like 'data', 'result', 'payload'
      if (!json.containsKey('employees') && !json.containsKey('action') && !json.containsKey('response') && !json.containsKey('message')) {
        if (json['data'] is Map) {
          json = Map<String, dynamic>.from(json['data'] as Map);
        } else if (json['result'] is Map) {
          json = Map<String, dynamic>.from(json['result'] as Map);
        } else if (json['data'] is List) {
          json = {'employees': json['data']};
        } else if (json['result'] is List) {
          json = {'employees': json['result']};
        }
      }
    } else {
      return AiChatActionResponse(message: jsonInput.toString());
    }

    // Parse missingFields safely
    List<String> missing = [];
    if (json['missingFields'] is List) {
      missing = (json['missingFields'] as List)
          .map((e) => e?.toString() ?? '')
          .where((e) => e.trim().isNotEmpty)
          .toList();
    }

    // Parse leaveDuration as double safely
    double? duration;
    final rawDuration = json['leaveDuration'];
    if (rawDuration != null) {
      if (rawDuration is num) {
        duration = rawDuration.toDouble();
      } else {
        duration = double.tryParse(rawDuration.toString());
      }
    }

    final rawEmployee = json['employeeName'] ??
        json['empName'] ??
        json['userName'] ??
        json['employee'] ??
        json['user'] ??
        json['targetUser'] ??
        json['targetEmployee'];

    final rawEmpId = json['empId'] ??
        json['emp_id'] ??
        json['employeeId'] ??
        json['userId'] ??
        json['id'];

    int? parsedEmpId;
    if (rawEmpId != null) {
      if (rawEmpId is num) {
        parsedEmpId = rawEmpId.toInt();
      } else {
        parsedEmpId = int.tryParse(rawEmpId.toString());
      }
    }

    // Parse employees list safely from any standard key
    List<AiEmployeeSummaryItem> parsedEmployees = [];
    final rawEmployees = json['employees'] ?? json['employeeList'] ?? json['empList'] ?? json['users'];
    if (rawEmployees is List) {
      parsedEmployees = rawEmployees
          .where((e) => e != null)
          .map((e) => AiEmployeeSummaryItem.fromJson(e))
          .where((e) => e.name.trim().isNotEmpty || e.summary.trim().isNotEmpty)
          .toList();
    }

    // Parse token usage
    AiTokenUsage? parsedTokenUsage;
    if (json['tokenUsage'] != null) {
      parsedTokenUsage = AiTokenUsage.fromJson(json['tokenUsage']);
    }

    // Determine totalSummary safely, or auto-compute from employee list if missing
    String? totalSum = json['totalSummary']?.toString() ??
        json['total_summary']?.toString() ??
        json['overallSummary']?.toString() ??
        json['overall_summary']?.toString() ??
        json['attendanceSummary']?.toString() ??
        json['summary']?.toString();
    if ((totalSum == null || totalSum.trim().isEmpty) && parsedEmployees.isNotEmpty) {
      int p = 0;
      int a = 0;
      for (final emp in parsedEmployees) {
        final pc = int.tryParse(emp.presentCount ?? '');
        final ac = int.tryParse(emp.absentCount ?? '');
        if (pc != null) p += pc;
        if (ac != null) a += ac;
      }
      if (p > 0 && a == 0) {
        totalSum = 'All ${parsedEmployees.length} employee${parsedEmployees.length > 1 ? 's' : ''} are present today.';
      } else if (p == 0 && a > 0) {
        totalSum = 'All ${parsedEmployees.length} employee${parsedEmployees.length > 1 ? 's' : ''} are absent today.';
      } else if (p > 0 || a > 0) {
        totalSum = '${parsedEmployees.length} Employees: $p Present, $a Absent';
      } else {
        totalSum = 'Found ${parsedEmployees.length} employee${parsedEmployees.length > 1 ? 's' : ''}.';
      }
    }

    // Determine message text from various standard webhook/LLM response keys:
    // 'response', 'message', 'msg', 'text', 'reply', 'content', 'output', 'answer', 'result'
    final rawMsg = json['response'] ??
        json['message'] ??
        json['msg'] ??
        json['text'] ??
        json['reply'] ??
        json['content'] ??
        json['output'] ??
        json['answer'] ??
        json['result'];

    String msg = '';
    if (rawMsg != null) {
      if (rawMsg is String) {
        msg = rawMsg.trim();
      } else if (rawMsg is Map && rawMsg.containsKey('content')) {
        msg = rawMsg['content']?.toString().trim() ?? '';
      } else if (rawMsg is List) {
        msg = rawMsg.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty).join('\n').trim();
      } else {
        msg = rawMsg.toString().trim();
      }
    }

    if (msg.isEmpty && totalSum != null && totalSum.isNotEmpty) {
      msg = totalSum;
    }

    // If explicit success boolean is missing, infer success based on having data or a response message
    final bool isSuccess = json.containsKey('success')
        ? (json['success'] == true)
        : (parsedEmployees.isNotEmpty || (totalSum != null && totalSum.isNotEmpty) || msg.isNotEmpty);

    return AiChatActionResponse(
      success: isSuccess,
      action: json['action']?.toString(),
      intent: json['intent']?.toString(),
      route: json['route']?.toString(),
      requiresConfirmation: json['requiresConfirmation'] == true,
      readyToSubmit: json['readyToSubmit'] == true,
      leaveType: json['leaveType']?.toString() ?? '',
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      leaveDuration: duration,
      dayType: json['dayType']?.toString(),
      reason: json['reason']?.toString() ?? '',
      missingFields: missing,
      message: msg,
      rawJson: json,
      employeeName: rawEmployee?.toString(),
      empId: parsedEmpId,
      employees: parsedEmployees,
      totalSummary: totalSum,
      tokenUsage: parsedTokenUsage,
    );
  }
}

/// Represents an in-memory chat message displayed in the UI.
class AiChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final AiChatActionResponse? actionResponse;
  final bool isSending;
  final bool isError;

  const AiChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.actionResponse,
    this.isSending = false,
    this.isError = false,
  });

  AiChatMessage copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    AiChatActionResponse? actionResponse,
    bool? isSending,
    bool? isError,
  }) {
    return AiChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      actionResponse: actionResponse ?? this.actionResponse,
      isSending: isSending ?? this.isSending,
      isError: isError ?? this.isError,
    );
  }
}
