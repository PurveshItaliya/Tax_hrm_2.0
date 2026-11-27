import 'package:flutter/material.dart';
import 'package:tax_hrm/models/employes/getemployes.dart';
import 'package:tax_hrm/utils/colorsfile.dart';
import 'package:tax_hrm/utils/titlesfile.dart';

/// Quick suggestion chips shown above the input bar to help users initiate actions fast.
///
/// Features:
/// - Admin Mode:
///   1. Compact search icon that expands into a small text field on tap.
///   2. Top-side matching search results overlay (only filtered matches, not all).
///   3. Scrollable horizontal list displaying ALL active company employees.
/// - Main Menu Hints: Clean, essential options without unnecessary/cluttered extra chips.
/// - Highlights target employee in prompts when selected.
/// - Full Dark mode and Light mode support.
class AiQuickSuggestions extends StatefulWidget {
  final Function(String query) onSelect;
  final List<String> suggestions;
  final bool isAdmin;
  final List<String> employeeNames;
  final List<Employeelists> activeEmployees;
  final String selectedEmployee;
  final Function(String employeeName)? onSelectEmployee;

  const AiQuickSuggestions({
    super.key,
    required this.onSelect,
    this.suggestions = const [],
    this.isAdmin = false,
    this.employeeNames = const [],
    this.activeEmployees = const [],
    this.selectedEmployee = '',
    this.onSelectEmployee,
  });

  static const List<String> defaultAdminAllSuggestions = [
    "Today's Attendance Summary",
    "Today's Present Employees",
    "Today's Absent Employees",
    "Check Pending Leave Requests",
    "Who is on leave today?",
  ];

  static const List<String> defaultUserSuggestions = [
    "add today second half leave",
    "Apply casual leave for tomorrow",
    "Check my leave balance",
    "My attendance this month",
  ];

  @override
  State<AiQuickSuggestions> createState() => _AiQuickSuggestionsState();
}

class _AiQuickSuggestionsState extends State<AiQuickSuggestions> {
  bool isSearchOpen = false;
  late final TextEditingController searchController;
  late final FocusNode searchFocusNode;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    searchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  /// Returns active employees with currently selected employee placed first
  List<String> _getDisplayEmployeeList() {
    if (widget.selectedEmployee.isEmpty) {
      return widget.employeeNames;
    }
    final selected = widget.selectedEmployee;
    final others = widget.employeeNames
        .where((name) => name.toLowerCase() != selected.toLowerCase())
        .toList();
    return [selected, ...others];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ColorConst.isDark;
    final displaySuggestions = widget.suggestions.isNotEmpty
        ? widget.suggestions
        : (widget.isAdmin
            ? AiQuickSuggestions.defaultAdminAllSuggestions
            : AiQuickSuggestions.defaultUserSuggestions);

    final displayList = _getDisplayEmployeeList();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 1. Top-Side Search Results (fixed Slot 0: prevents index shifting) ──
          if (widget.isAdmin)
            (isSearchOpen && searchQuery.isNotEmpty)
                ? _buildTopSideSearchResults(isDark)
                : const SizedBox.shrink(
                    key: ValueKey('empty_top_search_results'),
                  ),

          // ── 2. Admin Employee Search Icon & Horizontal List of ALL Employees ──
          if (widget.isAdmin) ...[
            Container(
              key: const ValueKey('admin_employee_bar_container'),
              height: 32,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  // Small Search Icon / Small Text Field
                  if (!isSearchOpen)
                    _buildSmallSearchIcon(isDark)
                  else
                    _buildSmallSearchTextField(isDark),

                  const SizedBox(width: 8),

                  // Horizontal List of ALL Active Employees
                  Expanded(
                    child: ListView.separated(
                      key: const ValueKey('active_employees_horizontal_list'),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: displayList.length + 1,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          final isAll = widget.selectedEmployee.isEmpty;
                          return _buildQuickPill(
                            label: 'All',
                            isSelected: isAll,
                            isDark: isDark,
                            onTap: () => widget.onSelectEmployee?.call(''),
                          );
                        }

                        final empName = displayList[index - 1];
                        final isSelected = widget.selectedEmployee.toLowerCase() ==
                            empName.toLowerCase();

                        return _buildQuickPill(
                          label: empName,
                          isSelected: isSelected,
                          isDark: isDark,
                          onTap: () {
                            if (isSelected) {
                              widget.onSelectEmployee?.call('');
                            } else {
                              widget.onSelectEmployee?.call(empName);
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],

          // ── 3. Main Menu Quick Suggestions Chips Row ─────────────────
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: displaySuggestions.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = displaySuggestions[index];
                return InkWell(
                  onTap: () => widget.onSelect(item),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E20) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF2C2C2E)
                            : const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              Colors.black.withOpacity(isDark ? 0.25 : 0.03),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: ColorConst.themeColor.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(
                              _getSuggestionIcon(item),
                              size: 10,
                              color: ColorConst.themeColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        RichText(
                          text: TextSpan(
                            children: _buildHintSpans(item, isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Small search icon button shown when search is collapsed
  Widget _buildSmallSearchIcon(bool isDark) {
    return InkWell(
      key: const ValueKey('small_search_icon_button'),
      onTap: () {
        setState(() {
          isSearchOpen = true;
          searchQuery = '';
          searchController.clear();
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          searchFocusNode.requestFocus();
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF252528) : const Color(0xFFF1F5F9),
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE2E8F0),
            width: 0.8,
          ),
        ),
        child: Icon(
          Icons.search_rounded,
          size: 16,
          color: ColorConst.themeColor,
        ),
      ),
    );
  }

  /// Small compact text field shown when search icon is clicked
  Widget _buildSmallSearchTextField(bool isDark) {
    return Container(
      key: const ValueKey('search_text_field_container'),
      width: 145,
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252528) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ColorConst.themeColor,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: ColorConst.themeColor.withOpacity(0.15),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: 14,
            color: ColorConst.themeColor,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              key: const ValueKey('employee_search_text_field'),
              controller: searchController,
              focusNode: searchFocusNode,
              style: TextStyle(
                fontSize: 11.5,
                fontFamily: fontInterMediumString,
                color: isDark ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: 'Search...',
                hintStyle: TextStyle(
                  fontSize: 11.5,
                  fontFamily: fontInterRegularString,
                  color: ColorConst.textgrey,
                ),
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
              ),
              onChanged: (val) {
                setState(() {
                  searchQuery = val.trim();
                });
              },
            ),
          ),
          InkWell(
            onTap: () {
              setState(() {
                isSearchOpen = false;
                searchQuery = '';
                searchController.clear();
              });
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                Icons.close_rounded,
                size: 14,
                color: ColorConst.textgrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Top-side search results box displayed directly above the search bar
  Widget _buildTopSideSearchResults(bool isDark) {
    final query = searchQuery.trim().toLowerCase();
    final matches = widget.employeeNames.where((name) {
      return name.toLowerCase().contains(query);
    }).toList();

    return Container(
      key: const ValueKey('top_side_search_results_container'),
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 6),
      constraints: const BoxConstraints(maxHeight: 160),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E20) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF333336) : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.35 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: matches.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 16,
                    color: ColorConst.textgrey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'No employee found for "$searchQuery"',
                    style: TextStyle(
                      fontFamily: fontInterRegularString,
                      fontSize: 12,
                      color: ColorConst.textgrey,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                      left: 12, top: 6, bottom: 4, right: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'MATCHING EMPLOYEES (${matches.length})',
                        style: TextStyle(
                          fontFamily: fontInterSemiBoldString,
                          fontSize: 9.5,
                          letterSpacing: 0.5,
                          color: ColorConst.themeColor,
                        ),
                      ),
                      Text(
                        'Tap to select',
                        style: TextStyle(
                          fontFamily: fontInterRegularString,
                          fontSize: 9.5,
                          color: ColorConst.textgrey,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  thickness: 0.6,
                  color: isDark
                      ? const Color(0xFF2C2C2E)
                      : const Color(0xFFF1F5F9),
                ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    itemCount: matches.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      thickness: 0.5,
                      color: isDark
                          ? const Color(0xFF2C2C2E)
                          : const Color(0xFFF1F5F9),
                    ),
                    itemBuilder: (context, index) {
                      final name = matches[index];
                      final isSelected = widget.selectedEmployee.toLowerCase() ==
                          name.toLowerCase();

                      return InkWell(
                        onTap: () {
                          widget.onSelectEmployee?.call(name);
                          setState(() {
                            isSearchOpen = false;
                            searchQuery = '';
                            searchController.clear();
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          child: Row(
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: ColorConst.themeColor.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                                    style: TextStyle(
                                      fontFamily: fontInterBoldString,
                                      fontSize: 10.5,
                                      color: ColorConst.themeColor,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  name,
                                  style: TextStyle(
                                    fontFamily: isSelected
                                        ? fontInterSemiBoldString
                                        : fontInterMediumString,
                                    fontSize: 12,
                                    color: isSelected
                                        ? ColorConst.themeColor
                                        : (isDark
                                            ? Colors.white
                                            : Colors.black87),
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 15,
                                  color: ColorConst.themeColor,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  /// Builds a small shortcut pill for an employee
  Widget _buildQuickPill({
    required String label,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorConst.themeColor.withOpacity(isDark ? 0.3 : 0.15)
              : (isDark ? const Color(0xFF252528) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? ColorConst.themeColor
                : (isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE2E8F0)),
            width: isSelected ? 1.2 : 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected && label != 'All') ...[
              Icon(
                Icons.check_rounded,
                size: 11,
                color: ColorConst.themeColor,
              ),
              const SizedBox(width: 3.5),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily:
                    isSelected ? fontInterSemiBoldString : fontInterMediumString,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? ColorConst.themeColor
                    : (isDark ? Colors.white70 : const Color(0xFF475569)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds styled text spans, highlighting employee names in admin hints
  List<InlineSpan> _buildHintSpans(String text, bool isDark) {
    if (!widget.isAdmin || widget.employeeNames.isEmpty) {
      return [
        TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: fontInterMediumString,
            fontSize: 12,
            color: isDark ? Colors.white70 : const Color(0xFF374151),
          ),
        ),
      ];
    }

    for (final name in widget.employeeNames) {
      final idx = text.toLowerCase().indexOf(name.toLowerCase());
      if (idx != -1) {
        final before = text.substring(0, idx);
        final matched = text.substring(idx, idx + name.length);
        final after = text.substring(idx + name.length);
        return [
          if (before.isNotEmpty)
            TextSpan(
              text: before,
              style: TextStyle(
                fontFamily: fontInterMediumString,
                fontSize: 12,
                color: isDark ? Colors.white70 : const Color(0xFF374151),
              ),
            ),
          TextSpan(
            text: matched,
            style: TextStyle(
              fontFamily: fontInterSemiBoldString,
              fontSize: 12.2,
              fontWeight: FontWeight.bold,
              color: ColorConst.themeColor,
            ),
          ),
          if (after.isNotEmpty)
            TextSpan(
              text: after,
              style: TextStyle(
                fontFamily: fontInterMediumString,
                fontSize: 12,
                color: isDark ? Colors.white70 : const Color(0xFF374151),
              ),
            ),
        ];
      }
    }

    return [
      TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: fontInterMediumString,
          fontSize: 12,
          color: isDark ? Colors.white70 : const Color(0xFF374151),
        ),
      ),
    ];
  }

  IconData _getSuggestionIcon(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('present')) return Icons.check_circle_outline_rounded;
    if (lower.contains('absent')) return Icons.cancel_outlined;
    if (lower.contains('pending')) return Icons.pending_actions_rounded;
    if (lower.contains('punch')) return Icons.fingerprint_rounded;
    if (lower.contains('balance')) return Icons.account_balance_wallet_outlined;
    if (lower.contains('attendance') || lower.contains('summary')) {
      return Icons.assessment_outlined;
    }
    if (lower.contains('sick')) return Icons.healing_outlined;
    if (lower.contains('leave') || lower.contains('casual')) {
      return Icons.beach_access_rounded;
    }
    return Icons.auto_awesome;
  }
}
