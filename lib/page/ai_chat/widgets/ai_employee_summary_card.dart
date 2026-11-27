import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tax_hrm/models/ai_chat_models.dart';
import 'package:tax_hrm/utils/colorsfile.dart';
import 'package:tax_hrm/utils/titlesfile.dart';

/// Balanced medium-size employee attendance summary card.
///
/// Rules:
/// - Clean, readable medium sizing with comfortable padding and spacing.
/// - Summary message font size is medium (11.5) with clean dividers (NO nested inner boxes).
/// - If ALL employees in the list are Present or ALL are Absent:
///   Status is shown ONLY in the top header badge, NOT duplicated on each employee row.
/// - If list contains both categories (mixed Present & Absent):
///   Sorted with Absent first, showing a clean 1-line row with profile avatar (30px) + name (13px) + status indicator.
/// - Colors strictly adhere to: Theme Primary Color, Green (Present), and Red (Absent).
class AiEmployeeSummaryCard extends StatelessWidget {
  final AiChatActionResponse action;
  final DateTime? timestamp;

  const AiEmployeeSummaryCard({
    super.key,
    required this.action,
    this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ColorConst.isDark;
    final employees = action.employees;
    final hasTotalSummary = action.totalSummary != null &&
        action.totalSummary!.trim().isNotEmpty;

    // Detect if ALL employees share the same status (All Present or All Absent)
    final bool allPresent = employees.isNotEmpty &&
        employees.every((e) => e.isFullPresent);

    final bool allAbsent = employees.isNotEmpty &&
        employees.every((e) => e.isFullAbsent);

    final bool isAllSame = allPresent || allAbsent;

    // If mixed categories, sort absent first so admin/user sees absences immediately
    List<AiEmployeeSummaryItem> sortedEmployees = List.of(employees);
    if (employees.length > 1 && !isAllSame) {
      sortedEmployees.sort((a, b) {
        final aIsAbsent = a.isFullAbsent;
        final bIsAbsent = b.isFullAbsent;
        if (aIsAbsent && !bIsAbsent) return -1;
        if (!aIsAbsent && bIsAbsent) return 1;
        return a.name.compareTo(b.name);
      });
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E20) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE2E8F0),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── 1. Single Unified Header ──────────────────────────────────
          _buildHeader(context, isDark, allPresent, allAbsent),

          // ── 2. Total Summary Section (Medium text 11.5, NO inner box, simple divider) ──
          if (hasTotalSummary && employees.length != 1) ...[
            _buildTotalSummarySection(context, isDark),
          ],

          // ── 3. Employee Breakdown ────────────────────────────────────
          if (employees.length == 1) ...[
            // Single User-Wise Summary View (Clean, medium, no inner box)
            _buildSingleUserSummaryCard(context, employees.first, isDark),
          ] else if (employees.length > 1) ...[
            // Multi-User Breakdown List
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 4),
              child: Row(
                children: [
                  Text(
                    'Employees (${employees.length})',
                    style: TextStyle(
                      fontFamily: fontInterSemiBoldString,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : ColorConst.settingTextColors,
                    ),
                  ),
                  const Spacer(),
                  if (!isAllSame)
                    Text(
                      'Absent sorted first',
                      style: TextStyle(
                        fontFamily: fontInterRegularString,
                        fontSize: 10.5,
                        color: ColorConst.textgrey,
                      ),
                    ),
                ],
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              itemCount: sortedEmployees.length,
              separatorBuilder: (_, _) => Divider(
                color: isDark ? const Color(0xFF28282A) : const Color(0xFFF1F5F9),
                height: 8,
                thickness: 0.6,
              ),
              itemBuilder: (context, index) {
                final emp = sortedEmployees[index];
                return _buildCompactEmployeeRow(context, emp, isDark, isAllSame);
              },
            ),
          ] else if (!hasTotalSummary && action.message.trim().isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                action.message.trim(),
                style: TextStyle(
                  fontFamily: fontInterRegularString,
                  fontSize: 12.5,
                  color: isDark ? Colors.white70 : const Color(0xFF334155),
                  height: 1.4,
                ),
              ),
            ),
          ],

          // ── 4. Footer (Timestamp ONLY) ────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: isDark ? Colors.black12 : const Color(0xFFFAFAFA),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(13),
                bottomRight: Radius.circular(13),
              ),
              border: Border(
                top: BorderSide(
                  color: isDark ? const Color(0xFF262628) : const Color(0xFFF1F5F9),
                  width: 0.8,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  DateFormat('hh:mm a').format(timestamp ?? DateTime.now()),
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
      ),
    );
  }

  /// Single unified header: shows Title, clean date subtitle, and summary count badge
  Widget _buildHeader(
    BuildContext context,
    bool isDark,
    bool allPresent,
    bool allAbsent,
  ) {
    final title = action.cardTitle;
    final dateRange = action.formattedDateRange;

    final isAbsentView = allAbsent ||
        title.contains('Absent') ||
        (action.totalAbsentCount > 0 && action.totalPresentCount == 0);
    final isPresentView = allPresent ||
        title.contains('Present') ||
        (action.totalPresentCount > 0 && action.totalAbsentCount == 0);

    final IconData headerIcon = isAbsentView
        ? Icons.person_off_rounded
        : (isPresentView
            ? Icons.how_to_reg_rounded
            : (action.employees.length == 1
                ? Icons.person_rounded
                : Icons.groups_rounded));

    final Color accentColor = isAbsentView
        ? ColorConst.redDarkColors
        : (isPresentView ? ColorConst.present : ColorConst.themeColor);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(isDark ? 0.14 : 0.07),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(13),
          topRight: Radius.circular(13),
        ),
        border: Border(
          bottom: BorderSide(
            color: accentColor.withOpacity(isDark ? 0.22 : 0.12),
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: accentColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              headerIcon,
              size: 15,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: fontInterBoldString,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : ColorConst.settingTextColors,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  (dateRange != null && dateRange.isNotEmpty)
                      ? dateRange
                      : DateFormat('d MMM yyyy').format(timestamp ?? DateTime.now()),
                  style: TextStyle(
                    fontFamily: fontInterRegularString,
                    fontSize: 11,
                    color: isDark ? Colors.white60 : ColorConst.textgrey,
                  ),
                ),
              ],
            ),
          ),
          _buildHeaderBadge(isDark, allPresent, allAbsent),
        ],
      ),
    );
  }

  /// Displays the overall/total summary cleanly with medium font (11.5) and divider (NO inner box)
  Widget _buildTotalSummarySection(BuildContext context, bool isDark) {
    final text = (action.totalSummary ?? '').trim();
    if (text.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Text(
            text,
            style: TextStyle(
              fontFamily: fontInterRegularString,
              fontSize: 11.5,
              color: isDark ? Colors.white70 : const Color(0xFF334155),
              height: 1.4,
            ),
          ),
        ),
        Divider(
          color: isDark ? const Color(0xFF28282A) : const Color(0xFFE2E8F0),
          height: 1,
          thickness: 0.8,
        ),
      ],
    );
  }

  /// Specialized medium view for single-employee query (NO inner box, readable font)
  Widget _buildSingleUserSummaryCard(
    BuildContext context,
    AiEmployeeSummaryItem emp,
    bool isDark,
  ) {
    final p = emp.presentCount;
    final a = emp.absentCount;
    final hasHoliday = emp.holidayInfo != null &&
        emp.holidayInfo != '0 hours 0 minutes' &&
        emp.holidayInfo != '0 hours 0 mins';
    final hasLeave = emp.paidLeaveInfo != null &&
        emp.paidLeaveInfo != '0 hours 0 minutes' &&
        emp.paidLeaveInfo != '0 hours 0 mins';
    final summaryText = emp.displaySummary;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Single Line: Avatar + Name + Status Pill
          Row(
            children: [
              _buildAvatar(emp, isDark, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  emp.name,
                  style: TextStyle(
                    fontFamily: fontInterBoldString,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : ColorConst.settingTextColors,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _buildCompactStatusBadge(emp, isDark),
            ],
          ),

          const SizedBox(height: 8),
          Divider(
            color: isDark ? const Color(0xFF28282A) : const Color(0xFFE2E8F0),
            height: 12,
            thickness: 0.8,
          ),
          const SizedBox(height: 6),

          // Stat Pills (Present: Green, Absent: Red, Leave/Holiday: Theme Color)
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: [
              if (p != null)
                _buildStatPill(
                  label: 'Present',
                  value: '$p Days',
                  color: ColorConst.present,
                  isDark: isDark,
                ),
              if (a != null)
                _buildStatPill(
                  label: 'Absent',
                  value: '$a Days',
                  color: ColorConst.redDarkColors,
                  isDark: isDark,
                ),
              if (hasLeave)
                _buildStatPill(
                  label: 'Leave',
                  value: emp.paidLeaveInfo!,
                  color: ColorConst.themeColor,
                  isDark: isDark,
                ),
              if (hasHoliday)
                _buildStatPill(
                  label: 'Holiday',
                  value: emp.holidayInfo!,
                  color: ColorConst.themeColor,
                  isDark: isDark,
                ),
            ],
          ),

          // User Summary Note: Medium font size 11.5, no inner box
          if (summaryText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              summaryText,
              style: TextStyle(
                fontFamily: fontInterRegularString,
                fontSize: 11.5,
                color: isDark ? Colors.white70 : const Color(0xFF475569),
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatPill({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withOpacity(0.35),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4.5),
          Text(
            '$label: $value',
            style: TextStyle(
              fontFamily: fontInterSemiBoldString,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Header status badge:
  /// - If ALL Present: "${count} Present" in Green
  /// - If ALL Absent: "${count} Absent" in Red
  /// - If Mixed: "${p} Present · ${a} Absent" (Green and Red)
  Widget _buildHeaderBadge(bool isDark, bool allPresent, bool allAbsent) {
    final employees = action.employees;
    final p = action.totalPresentCount > 0
        ? action.totalPresentCount
        : (allPresent ? employees.length : 0);
    final a = action.totalAbsentCount > 0
        ? action.totalAbsentCount
        : (allAbsent ? employees.length : 0);

    if (allAbsent || (a > 0 && p == 0)) {
      final count = a > 0 ? a : employees.length;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: ColorConst.redDarkColors.withOpacity(isDark ? 0.22 : 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: ColorConst.redDarkColors.withOpacity(0.35),
            width: 0.8,
          ),
        ),
        child: Text(
          '$count Absent',
          style: TextStyle(
            fontFamily: fontInterSemiBoldString,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: ColorConst.redDarkColors,
          ),
        ),
      );
    }

    if (allPresent || (p > 0 && a == 0)) {
      final count = p > 0 ? p : employees.length;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: ColorConst.present.withOpacity(isDark ? 0.22 : 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: ColorConst.present.withOpacity(0.35),
            width: 0.8,
          ),
        ),
        child: Text(
          '$count Present',
          style: TextStyle(
            fontFamily: fontInterSemiBoldString,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: ColorConst.present,
          ),
        ),
      );
    }

    if (p > 0 && a > 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            margin: const EdgeInsets.only(right: 5),
            decoration: BoxDecoration(
              color: ColorConst.present.withOpacity(isDark ? 0.2 : 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: ColorConst.present.withOpacity(0.35),
                width: 0.8,
              ),
            ),
            child: Text(
              '$p P',
              style: TextStyle(
                fontFamily: fontInterSemiBoldString,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: ColorConst.present,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: ColorConst.redDarkColors.withOpacity(isDark ? 0.2 : 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: ColorConst.redDarkColors.withOpacity(0.35),
                width: 0.8,
              ),
            ),
            child: Text(
              '$a A',
              style: TextStyle(
                fontFamily: fontInterSemiBoldString,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: ColorConst.redDarkColors,
              ),
            ),
          ),
        ],
      );
    }

    if (employees.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: ColorConst.themeColor.withOpacity(isDark ? 0.2 : 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: ColorConst.themeColor.withOpacity(0.3),
            width: 0.8,
          ),
        ),
        child: Text(
          '${employees.length} Total',
          style: TextStyle(
            fontFamily: fontInterSemiBoldString,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: ColorConst.themeColor,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  /// Single-line employee row:
  /// - Profile image (30px) and name in 1 line.
  /// - If all are present or all are absent: NO row status badge (shown at top only).
  /// - If mixed categories: status indicator pill (Green for present, Red for absent).
  Widget _buildCompactEmployeeRow(
    BuildContext context,
    AiEmployeeSummaryItem emp,
    bool isDark,
    bool isAllSame,
  ) {
    final bool isAbsent = emp.isFullAbsent;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.5, horizontal: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Profile Image Avatar (30x30)
          _buildAvatar(emp, isDark, size: 30),
          const SizedBox(width: 10),

          // 2. Employee Name in 1 line
          Expanded(
            child: Text(
              emp.name,
              style: TextStyle(
                fontFamily: fontInterMediumString,
                fontSize: 13,
                color: isDark ? Colors.white : ColorConst.settingTextColors,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // 3. Status indicator: ONLY shown if mixed categories.
          // If all are present or all are absent, status is only shown at top header!
          if (!isAllSame) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
              decoration: BoxDecoration(
                color: (isAbsent ? ColorConst.redDarkColors : ColorConst.present)
                    .withOpacity(isDark ? 0.18 : 0.08),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: (isAbsent ? ColorConst.redDarkColors : ColorConst.present)
                      .withOpacity(0.35),
                  width: 0.8,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isAbsent
                          ? ColorConst.redDarkColors
                          : ColorConst.present,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isAbsent ? 'Absent' : 'Present',
                    style: TextStyle(
                      fontFamily: fontInterSemiBoldString,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isAbsent
                          ? ColorConst.redDarkColors
                          : ColorConst.present,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Compact status badge for single-user view
  Widget _buildCompactStatusBadge(AiEmployeeSummaryItem emp, bool isDark) {
    if (emp.isFullPresent) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: ColorConst.present.withOpacity(isDark ? 0.16 : 0.08),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: ColorConst.present.withOpacity(0.35),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: 11,
              color: ColorConst.present,
            ),
            const SizedBox(width: 4),
            Text(
              'Present',
              style: TextStyle(
                fontFamily: fontInterMediumString,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: ColorConst.present,
              ),
            ),
          ],
        ),
      );
    }

    if (emp.isFullAbsent) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: ColorConst.redDarkColors.withOpacity(isDark ? 0.16 : 0.08),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: ColorConst.redDarkColors.withOpacity(0.35),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cancel_rounded,
              size: 11,
              color: ColorConst.redDarkColors,
            ),
            const SizedBox(width: 4),
            Text(
              'Absent',
              style: TextStyle(
                fontFamily: fontInterMediumString,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: ColorConst.redDarkColors,
              ),
            ),
          ],
        ),
      );
    }

    final p = emp.presentCount;
    final a = emp.absentCount;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (p != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: ColorConst.present.withOpacity(isDark ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: ColorConst.present.withOpacity(0.3),
                width: 0.8,
              ),
            ),
            child: Text(
              '$p P',
              style: TextStyle(
                fontFamily: fontInterSemiBoldString,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: ColorConst.present,
              ),
            ),
          ),
        if (a != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
            decoration: BoxDecoration(
              color: ColorConst.redDarkColors.withOpacity(isDark ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: ColorConst.redDarkColors.withOpacity(0.3),
                width: 0.8,
              ),
            ),
            child: Text(
              '$a A',
              style: TextStyle(
                fontFamily: fontInterSemiBoldString,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: ColorConst.redDarkColors,
              ),
            ),
          ),
      ],
    );
  }

  /// Safe avatar builder: Uses [CachedNetworkImage] with employee initials fallback.
  Widget _buildAvatar(AiEmployeeSummaryItem emp, bool isDark, {double size = 30}) {
    final initials = _getInitials(emp.name);
    final imageUrl = emp.resolvedImageUrl;
    final fontSize = size > 26 ? 11.0 : 9.5;

    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: ColorConst.themeColor.withOpacity(isDark ? 0.22 : 0.12),
        child: (imageUrl != null && imageUrl.isNotEmpty)
            ? CachedNetworkImage(
                imageUrl: imageUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                placeholder: (context, url) => Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontFamily: fontInterBoldString,
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      color: ColorConst.themeColor,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontFamily: fontInterBoldString,
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      color: ColorConst.themeColor,
                    ),
                  ),
                ),
              )
            : Center(
                child: Text(
                  initials,
                  style: TextStyle(
                    fontFamily: fontInterBoldString,
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    color: ColorConst.themeColor,
                  ),
                ),
              ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return 'EM';
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length.clamp(1, 2)).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}