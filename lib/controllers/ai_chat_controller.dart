import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tax_hrm/models/ai_chat_models.dart';
import 'package:tax_hrm/models/employes/getemployes.dart';
import 'package:tax_hrm/models/fixeddat.dart';
import 'package:tax_hrm/page/leave/applyleavepage.dart';
import 'package:tax_hrm/repositories/ai_chat_repository.dart';
import 'package:tax_hrm/utils/navigation.dart';
import 'package:tax_hrm/widigets/toastmessage.dart';

/// GetX controller managing UI state, messaging, and action workflows for the AI Assistant.
///
/// Follows Master Controller Rules (Rule 9 & 14):
/// - Manages Rx variables and reactive UI state
/// - Delegates all data flow and caching to AiChatRepository
/// - Disposes all controllers, listeners, and focus nodes in onClose()
class AiChatController extends GetxController {
  final AiChatRepository _repository;

  AiChatController({AiChatRepository? repository})
      : _repository = repository ?? AiChatRepository();

  // ── Observables ───────────────────────────────────────────
  final RxList<AiChatMessage> messages = <AiChatMessage>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmittingDirectLeave = false.obs;
  final RxBool hasInputText = false.obs;
  final RxList<String> companyLeaveTypes = <String>[].obs;
  final RxBool isLoadingLeaveTypes = false.obs;

  // ── Admin & Hints Observables ─────────────────────────────
  final RxBool isAdmin = false.obs;
  final RxList<String> employeeNames = <String>[].obs;
  final RxList<Employeelists> activeEmployees = <Employeelists>[].obs;
  final RxString selectedEmployeeFilter = ''.obs;
  final RxList<String> quickHints = <String>[].obs;
  final RxString editingMessageText = ''.obs;

  // ── Form & Scroll Controllers ─────────────────────────────
  late final TextEditingController textController;
  late final ScrollController scrollController;
  late final FocusNode focusNode;

  String _activeSessionKey = '';

  @override
  void onInit() {
    super.onInit();
    textController = TextEditingController();
    scrollController = ScrollController();
    focusNode = FocusNode();

    textController.addListener(_onTextChanged);

    syncRoleAndSession();
  }

  /// Syncs role (Admin vs Employee), detects role or user switches, and resets or loads session
  void syncRoleAndSession({bool force = false}) {
    final currentKey = AiChatRepository.getCurrentSessionKey();
    final role = (curentUser is Map && curentUser['Role'] != null)
        ? curentUser['Role'].toString().trim().toLowerCase()
        : (curentUser is Map && curentUser['role'] != null)
            ? curentUser['role'].toString().trim().toLowerCase()
            : '';
    final currentIsAdmin = role == 'admin' || role == 'sub-admin';

    // If session or role changed, or if forced, reset state cleanly
    if (force || _activeSessionKey != currentKey || isAdmin.value != currentIsAdmin) {
      debugPrint('[AI_CHAT_CONTROLLER] Session sync: $_activeSessionKey -> $currentKey (isAdmin: $currentIsAdmin)');
      _activeSessionKey = currentKey;
      isAdmin.value = currentIsAdmin;
      selectedEmployeeFilter.value = '';
      editingMessageText.value = '';
      activeEmployees.clear();
      employeeNames.clear();
      messages.clear();

      loadHints();
      _loadInitialMessages();
      loadCompanyLeaveTypes();
    }
  }

  /// Sets the message to edit in the bottom text box and focuses the keyboard
  void editUserMessage(String text) {
    editingMessageText.value = text;
    textController.text = text;
    textController.selection = TextSelection.fromPosition(
      TextPosition(offset: text.length),
    );
    hasInputText.value = text.trim().isNotEmpty;
    focusNode.requestFocus();
  }

  /// Cancels message editing
  void cancelEditUserMessage() {
    editingMessageText.value = '';
    textController.clear();
    hasInputText.value = false;
  }

  /// Prepares quick suggestions / hints according to role (Admin vs Employee).
  Future<void> loadHints() async {
    if (!isAdmin.value) {
      activeEmployees.clear();
      employeeNames.clear();
      selectedEmployeeFilter.value = '';
      _generateHints();
      return;
    }

    // Admin Mode: Load active employees for current company
    final int currentCompanyId = (selectedcurentcompany?.companyId != null &&
            selectedcurentcompany!.companyId! > 0)
        ? selectedcurentcompany!.companyId!
        : (curentUser is Map && curentUser['CompanyId'] != null)
            ? int.tryParse(curentUser['CompanyId'].toString()) ?? 0
            : 0;

    // Filter memory cache strictly by active status and current company
    final inMemoryActive = allManinEmplyeList.where((emp) {
      if (emp.isActive == false) return false;
      if (emp.flag != null && emp.flag!.trim().toUpperCase() == 'D') return false;
      if (currentCompanyId > 0 && emp.companyId != null && emp.companyId! > 0) {
        if (emp.companyId != currentCompanyId) return false;
      }
      return '${emp.firstName ?? ''} ${emp.lastName ?? ''}'.trim().isNotEmpty;
    }).toList();

    if (inMemoryActive.isNotEmpty) {
      activeEmployees.assignAll(inMemoryActive);
      final names = inMemoryActive
          .map((e) => '${e.firstName ?? ''} ${e.lastName ?? ''}'.trim())
          .toSet()
          .toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      employeeNames.assignAll(names);
    }

    _generateHints();
    _refreshEmployeeNamesInBackground();
  }

  Future<void> _refreshEmployeeNamesInBackground() async {
    if (!isAdmin.value) return;
    try {
      final list = await _repository.getCompanyEmployees();
      if (list.isNotEmpty && isAdmin.value) {
        activeEmployees.assignAll(list);
        final names = list
            .map((e) => '${e.firstName ?? ''} ${e.lastName ?? ''}'.trim())
            .where((n) => n.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        employeeNames.assignAll(names);
      }
    } catch (e) {
      debugPrint('[AI_CHAT_CONTROLLER] Error refreshing employee names: $e');
    }
  }

  void _generateHints() {
    if (!isAdmin.value) {
      // ── Scenario C: Regular Employee (Self-Service) ───────────────
      quickHints.assignAll([
        'add today second half leave',
        'Apply casual leave for tomorrow',
        'Check my leave balance',
        'My attendance this month',
      ]);
      return;
    }

    if (selectedEmployeeFilter.value.isNotEmpty) {
      // ── Scenario B: Admin with Specific Employee Selected ────────
      final name = selectedEmployeeFilter.value;
      quickHints.assignAll([
        'Apply casual leave for $name tomorrow',
        'Sick leave for $name for 1 day',
        '$name attendance this month',
        'Check $name leave balance',
      ]);
    } else {
      // ── Scenario A: Admin with "All" Selected (Company Wide) ──────
      // Note: Do NOT show "Apply leave" here because leave is applied only for a specific employee!
      quickHints.assignAll([
        "Today's Attendance Summary",
        "Today's Present Employees",
        "Today's Absent Employees",
        "Check Pending Leave Requests",
        "Who is on leave today?",
      ]);
    }
  }

  void selectEmployeeFilter(String employeeName) {
    if (selectedEmployeeFilter.value.toLowerCase() == employeeName.toLowerCase()) {
      selectedEmployeeFilter.value = '';
    } else {
      selectedEmployeeFilter.value = employeeName;
    }
    _generateHints();
  }

  /// Loads company leave types from HRM master list
  Future<void> loadCompanyLeaveTypes() async {
    if (companyLeaveTypes.isNotEmpty) return;
    isLoadingLeaveTypes.value = true;
    try {
      final list = await _repository.getCompanyLeaveTypes();
      final names = list
          .map((e) => (e.leaveTypeFName ?? '').trim())
          .where((n) => n.isNotEmpty)
          .toList();
      if (names.isNotEmpty) {
        companyLeaveTypes.assignAll(names);
      }
    } catch (e) {
      debugPrint('[AI_CHAT_CONTROLLER] Error loading leave types: $e');
    } finally {
      isLoadingLeaveTypes.value = false;
    }
  }

  void _onTextChanged() {
    final hasText = textController.text.trim().isNotEmpty;
    if (hasInputText.value != hasText) {
      hasInputText.value = hasText;
    }
  }

  void _loadInitialMessages() {
    final cached = _repository.getCachedMessages();
    if (cached.isNotEmpty) {
      messages.assignAll(cached);
    } else {
      // Friendly greeting message from AI Assistant
      final rawUserName = curentUser is Map
          ? (curentUser['UserName'] ??
             curentUser['Username'] ??
             curentUser['userName'])
          : null;
      final userName = (rawUserName != null && rawUserName.toString().trim().isNotEmpty)
          ? rawUserName.toString().trim()
          : 'there';

      final welcomeText = isAdmin.value
          ? 'Hello $userName! 👋 (Admin Mode)\nI am your TAX HRM AI Assistant. You can check attendance summaries, present/absent employee lists, or select an employee from above to apply leave.\n\nTry tapping: "Today\'s Attendance Summary"'
          : 'Hello $userName! 👋\nI am your TAX HRM AI Assistant. You can ask me to apply for leaves, check attendance, or check your leave balance.\n\nTry saying: "add today second half leave"';

      final welcomeMsg = AiChatMessage(
        id: 'welcome_1',
        text: welcomeText,
        isUser: false,
        timestamp: DateTime.now(),
      );
      messages.add(welcomeMsg);
      _repository.cacheMessage(welcomeMsg);
    }
  }

  /// Sends a chat message to the AI webhook and updates the chat feed.
  Future<void> sendMessage([String? customText]) async {
    final textToSend = (customText ?? textController.text).trim();
    if (textToSend.isEmpty || isLoading.value) return;

    editingMessageText.value = '';
    if (customText == null) {
      textController.clear();
      hasInputText.value = false;
    }

    // 1. Add User Message
    final userMessage = AiChatMessage(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      text: textToSend,
      isUser: true,
      timestamp: DateTime.now(),
    );

    messages.add(userMessage);
    _repository.cacheMessage(userMessage);
    _scrollToBottom();

    // Detect target employee name from prompt if admin
    String? detectedEmployee;
    if (isAdmin.value && employeeNames.isNotEmpty) {
      final lowerText = textToSend.toLowerCase();
      for (final name in employeeNames) {
        if (lowerText.contains(name.toLowerCase())) {
          detectedEmployee = name;
          break;
        }
      }
    }
    if (detectedEmployee == null && selectedEmployeeFilter.value.isNotEmpty) {
      detectedEmployee = selectedEmployeeFilter.value;
    }

    // 2. Trigger loading & call API via Repository
    isLoading.value = true;
    try {
      final response = await _repository.sendUserMessage(textToSend);

      AiChatActionResponse finalResponse = response;
      if (detectedEmployee != null &&
          (response.employeeName == null || response.employeeName!.isEmpty)) {
        finalResponse = response.copyWith(employeeName: detectedEmployee);
      }

      // Also ensure empId is resolved if employeeName is present
      if (finalResponse.employeeName != null && finalResponse.employeeName!.trim().isNotEmpty) {
        if (finalResponse.empId == null || finalResponse.empId == 0) {
          final target = finalResponse.employeeName!.trim().toLowerCase();
          for (final emp in activeEmployees) {
            final first = (emp.firstName ?? '').trim().toLowerCase();
            final last = (emp.lastName ?? '').trim().toLowerCase();
            final full = '$first $last'.trim();
            if (full == target || first == target || full.contains(target)) {
              if (emp.id != null && emp.id! > 0) {
                finalResponse = finalResponse.copyWith(empId: emp.id);
                break;
              }
            }
          }
        }
      }

      final botMessage = AiChatMessage(
        id: 'bot_${DateTime.now().millisecondsSinceEpoch}',
        text: finalResponse.displayMessage,
        isUser: false,
        timestamp: DateTime.now(),
        actionResponse: (finalResponse.isLeaveConfirmation ||
                finalResponse.hasEmployeeSummaries)
            ? finalResponse
            : null,
      );

      messages.add(botMessage);
      _repository.cacheMessage(botMessage);
    } catch (e) {
      final errorMessage = AiChatMessage(
        id: 'err_${DateTime.now().millisecondsSinceEpoch}',
        text: 'An error occurred while connecting. Please try again.',
        isUser: false,
        timestamp: DateTime.now(),
        isError: true,
      );
      messages.add(errorMessage);
      _repository.cacheMessage(errorMessage);
    } finally {
      isLoading.value = false;
      _scrollToBottom();
    }
  }

  /// Directly creates the leave in the HRM system using CreateEmpLeave API.
  /// Requires reason; does not allow static fallback.
  Future<bool> handleDirectLeaveSubmit(
    AiChatActionResponse action, [
    String? chosenLeaveType,
    String? chosenReason,
  ]) async {
    final effectiveLeaveType =
        (chosenLeaveType ?? action.leaveType ?? '').trim();

    final effectiveReason =
        (chosenReason ?? action.reason ?? '').trim();

    if (effectiveLeaveType.isEmpty &&
        action.missingFields.any((f) => f.toLowerCase().contains('leave') || f.toLowerCase().contains('type'))) {
      showtoastmessage('Please select a Leave Type first');
      return false;
    }

    if (effectiveReason.isEmpty) {
      showtoastmessage('Please enter reason for your leave');
      return false;
    }

    if (isSubmittingDirectLeave.value) return false;
    isSubmittingDirectLeave.value = true;

    try {
      final result = await _repository.submitDirectLeave(
        action: action,
        selectedLeaveTypeName:
            effectiveLeaveType.isNotEmpty ? effectiveLeaveType : null,
        customReason: effectiveReason,
      );

      if (result.success == true) {
        showtoastmessage('Leave applied successfully');

        // Mark the action response on the original message as submitted
        for (int i = 0; i < messages.length; i++) {
          if (messages[i].actionResponse == action) {
            messages[i] = messages[i].copyWith(
              actionResponse: action.copyWith(
                isSubmitted: true,
                reason: effectiveReason,
                leaveType: effectiveLeaveType.isNotEmpty ? effectiveLeaveType : action.leaveType,
              ),
            );
            break;
          }
        }

        final empDisplayName = (action.employeeName != null &&
                action.employeeName!.trim().isNotEmpty)
            ? action.employeeName!.trim()
            : '';

        final confirmationText =
            '✅ Leave applied successfully!\n'
            '${empDisplayName.isNotEmpty ? "• Employee: $empDisplayName\n" : ""}'
            '• Leave Type: ${effectiveLeaveType.isNotEmpty ? effectiveLeaveType : "Leave"}\n'
            '• Period: ${action.dayType ?? (action.isHalfDay ? "Second Half" : "Full Day")} (${action.leaveDuration ?? (action.isHalfDay ? 0.5 : 1.0)} Day)\n'
            '• Dates: ${action.startDate ?? ""} to ${action.endDate ?? action.startDate ?? ""}\n'
            '• Reason: $effectiveReason\n'
            '• Status: ${(curentUser is Map && curentUser["Role"] == "Admin") ? "Approved" : "Pending Approval"}';

        final botMsg = AiChatMessage(
          id: 'applied_${DateTime.now().millisecondsSinceEpoch}',
          text: confirmationText,
          isUser: false,
          timestamp: DateTime.now(),
        );

        messages.add(botMsg);
        _repository.cacheMessage(botMsg);
        _scrollToBottom();
        return true;
      } else {
        showtoastmessage('Failed to apply leave. Please check eligible leave or tap Edit.');
        return false;
      }
    } catch (e) {
      showtoastmessage('Error applying leave: $e');
      return false;
    } finally {
      isSubmittingDirectLeave.value = false;
    }
  }

  /// Backward-compatible handleConfirm alias
  void handleConfirm(AiChatActionResponse action, [String? chosenLeaveType, String? chosenReason]) {
    handleDirectLeaveSubmit(action, chosenLeaveType, chosenReason);
  }

  /// Handles "Edit" action: Navigates to ApplyLeavePage with all pre-filled fields.
  void handleEdit(BuildContext context, AiChatActionResponse action) {
    String? empName = action.employeeName;
    if ((empName == null || empName.trim().isEmpty) && selectedEmployeeFilter.value.isNotEmpty) {
      empName = selectedEmployeeFilter.value;
    }

    int? empId = action.empId;
    Employeelists? matchedEmployee;

    if (activeEmployees.isNotEmpty) {
      if (empId != null && empId > 0) {
        try {
          matchedEmployee = activeEmployees.firstWhere((e) => e.id == empId);
        } catch (_) {}
      }
      if (matchedEmployee == null && empName != null && empName.trim().isNotEmpty) {
        final target = empName.trim().toLowerCase();
        for (final emp in activeEmployees) {
          final first = (emp.firstName ?? '').trim().toLowerCase();
          final last = (emp.lastName ?? '').trim().toLowerCase();
          final full = '$first $last'.trim();
          if (full == target || first == target || full.contains(target)) {
            matchedEmployee = emp;
            empId ??= emp.id;
            break;
          }
        }
      }
    }

    final leaveDataMap = action.toLeaveDataMap();
    if (matchedEmployee != null) {
      leaveDataMap['employee'] = matchedEmployee;
      leaveDataMap['empId'] = matchedEmployee.id;
      leaveDataMap['employeeName'] =
          '${matchedEmployee.firstName ?? ''} ${matchedEmployee.lastName ?? ''}'.trim();
    } else {
      if (empId != null && empId > 0) leaveDataMap['empId'] = empId;
      if (empName != null && empName.trim().isNotEmpty) {
        leaveDataMap['employeeName'] = empName;
      }
    }

    nextScreen(
      context,
      ApplyLeavePage(
        isEdit: false,
        leaveData: leaveDataMap,
      ),
      onthenValue: (result) {
        if (result == true) {
          // If the user successfully submitted the leave on the form screen
          final confirmNotice = AiChatMessage(
            id: 'edit_saved_${DateTime.now().millisecondsSinceEpoch}',
            text: 'Leave application submitted successfully from the form.',
            isUser: false,
            timestamp: DateTime.now(),
          );
          messages.add(confirmNotice);
          _repository.cacheMessage(confirmNotice);
          _scrollToBottom();
        }
      },
    );
  }

  /// Rapidly supply a missing field (e.g. Leave Type: Casual Leave).
  void handleQuickSelect(String fieldName, String value) {
    sendMessage(value);
  }

  /// Clears active conversation.
  void clearChat() {
    _repository.clearCache();
    messages.clear();
    _loadInitialMessages();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void onClose() {
    textController.removeListener(_onTextChanged);
    textController.dispose();
    scrollController.dispose();
    focusNode.dispose();
    super.onClose();
  }
}
