import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tax_hrm/models/ai_chat_models.dart';
import 'package:tax_hrm/page/ai_chat/widgets/leave_confirmation_card.dart';
import 'package:tax_hrm/page/ai_chat/widgets/ai_employee_summary_card.dart';
import 'package:tax_hrm/utils/colorsfile.dart';
import 'package:tax_hrm/utils/titlesfile.dart';

/// Renders a single chat bubble in the AI Chat screen.
///
/// Supports user messages (right-aligned, brand gradient) and AI messages
/// (left-aligned, soft card with bot avatar and optional embedded action cards).
class AiChatBubble extends StatelessWidget {
  final AiChatMessage message;
  final Future<bool> Function(String? leaveType, String? reason) onConfirm;
  final VoidCallback onEdit;
  final void Function(String? leaveType, String? reason)? onEditWithDetails;
  final Function(String fieldName, String value)? onQuickSelect;
  final List<String>? availableLeaveTypes;
  final Function(String text)? onEditUserMessage;

  const AiChatBubble({
    super.key,
    required this.message,
    required this.onConfirm,
    required this.onEdit,
    this.onEditWithDetails,
    this.onQuickSelect,
    this.availableLeaveTypes,
    this.onEditUserMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return _buildUserBubble(context);
    } else {
      return _buildAiBubble(context);
    }
  }

  /// User message bubble (right-aligned)
  Widget _buildUserBubble(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxBubbleWidth = (size.width * 0.82).clamp(240.0, 560.0);

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10, left: 32),
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: ColorConst.themeColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(14),
            topRight: Radius.circular(3),
            bottomLeft: Radius.circular(14),
            bottomRight: Radius.circular(14),
          ),
          boxShadow: [
            BoxShadow(
              color: ColorConst.themeColor.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: TextStyle(
                fontFamily: fontInterRegularString,
                fontSize: 13.5,
                color: Colors.white,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onEditUserMessage != null) ...[
                  InkWell(
                    onTap: () => onEditUserMessage!(message.text),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 11,
                            color: Colors.white.withOpacity(0.9),
                          ),
                          const SizedBox(width: 2.5),
                          Text(
                            'Edit',
                            style: TextStyle(
                              fontFamily: fontInterMediumString,
                              fontSize: 10,
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  DateFormat('hh:mm a').format(message.timestamp),
                  style: TextStyle(
                    fontFamily: fontInterRegularString,
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.75),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.done_all_rounded,
                  size: 13,
                  color: Colors.white70,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// AI message bubble (left-aligned) - Circle icon removed, medium balanced spacing
  Widget _buildAiBubble(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxBubbleWidth = (size.width * 0.94).clamp(280.0, 680.0);
    final isDark = ColorConst.isDark;

    final action = message.actionResponse;
    final bool hasEmployeeSummary = action != null && action.hasEmployeeSummaries;
    final bool hasLeaveConfirmation = action != null && action.isLeaveConfirmation;

    // Check if message text is a duplicate of totalSummary or default summary placeholder.
    // If it is, suppress the top text bubble so the user sees ONLY the clean structured summary widget.
    final bool isDuplicateSummaryText = hasEmployeeSummary &&
        (message.text.trim().isEmpty ||
            message.text.trim() == action.totalSummary?.trim() ||
            message.text.trim() == action.message.trim() ||
            message.text.startsWith('Summary for') ||
            message.text.startsWith('Attendance summary for') ||
            message.text.startsWith('Absent Employees') ||
            message.text.startsWith('Present Employees'));

    final bool showTextBubble = !hasEmployeeSummary || !isDuplicateSummaryText;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10, right: 12),
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text bubble (only shown when not a duplicate of the action card)
            if (showTextBubble && message.text.trim().isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                margin: EdgeInsets.only(
                  bottom: (hasLeaveConfirmation || hasEmployeeSummary) ? 6 : 0,
                ),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E20) : Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(3),
                    topRight: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                    bottomRight: Radius.circular(14),
                  ),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF2C2C2E)
                        : const Color(0xFFE5E7EB),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.text,
                      style: TextStyle(
                        fontFamily: fontInterRegularString,
                        fontSize: 13.5,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('hh:mm a').format(message.timestamp),
                      style: TextStyle(
                        fontFamily: fontInterRegularString,
                        fontSize: 10,
                        color: ColorConst.textgrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Embedded Leave Confirmation Action Card
            if (hasLeaveConfirmation) ...[
              LeaveConfirmationCard(
                action: action,
                onConfirm: onConfirm,
                onEdit: onEdit,
                onEditWithDetails: onEditWithDetails,
                onQuickSelect: onQuickSelect,
                availableLeaveTypes: availableLeaveTypes,
              ),
            ],

            // Embedded Employee Attendance Summary Card
            if (hasEmployeeSummary) ...[
              AiEmployeeSummaryCard(
                action: action,
                timestamp: message.timestamp,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
