import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tax_hrm/provider/internetcheck.dart';
import 'package:tax_hrm/utils/colorsfile.dart';
import 'package:tax_hrm/utils/functionsFile.dart';
import 'package:tax_hrm/utils/navigation.dart';
import 'package:tax_hrm/utils/titlesfile.dart';
import 'package:tax_hrm/widigets/appbars.dart';

import '../../widigets/noInternetView.dart';

class WhatsNewPage extends StatefulWidget {
  const WhatsNewPage({super.key});

  @override
  State<WhatsNewPage> createState() => _WhatsNewPageState();
}

class _WhatsNewPageState extends State<WhatsNewPage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String _selectedVersion = 'All';

  late List<String> versions;
  late List<ReleaseNoteItem> releaseNotes;

  @override
  void initState() {
    super.initState();
    
    String version101 = Platform.isAndroid ? 'v1.0.1' : 'v1.0.0';
    String versionName101 = Platform.isAndroid ? 'Bug Fixes & Improvements' : 'Initial Release';
    
    String version102 = Platform.isAndroid ? 'v1.0.2' : 'v1.0.0';
    String versionName102 = Platform.isAndroid ? 'Force Update & Enhancements' : 'Initial Release';
    
    String version103 = Platform.isAndroid ? 'v1.0.3' : 'v1.0.2';
    String versionName103 = 'Major Updates & Enhancements';
    
    String version104 = 'v1.0.4';
    String versionName104 = 'Performance & Usability Enhancements';

    String version105 = 'v1.0.5';
    String versionName105 = 'Major Feature Enhancements';

    String version106 = 'v1.0.6';
    String versionName106 = 'Punch Widget & Enhancements';

    String version107 = 'v1.0.7';
    String versionName107 = 'Visit Module & Face Punch';

    String version108 = 'v1.0.8';
    String versionName108 = 'Punch Redesign & Enhancements';

    String version109 = 'v1.0.9';
    String versionName109 = 'Face Verification & Performance Enhancements';

    String version1011 = 'v1.0.11';
    String versionName1011 = 'Office Punch, Widget Themes & Face Verification';

    String version1012 = 'v1.0.12';
    String versionName1012 = 'Leaderboard Fixes & Performance Improvements';

    versions = Platform.isAndroid 
        ? ['All', 'v1.0.12', 'v1.0.11', 'v1.0.9', 'v1.0.8', 'v1.0.7', 'v1.0.6', 'v1.0.5', 'v1.0.4', 'v1.0.3', 'v1.0.2', 'v1.0.1', 'v1.0.0'] 
        : ['All', 'v1.0.12', 'v1.0.11', 'v1.0.9', 'v1.0.8', 'v1.0.7', 'v1.0.5', 'v1.0.4', 'v1.0.3', 'v1.0.2', 'v1.0.1', 'v1.0.0'];
    _selectedVersion = 'All';

    releaseNotes = [
      // Version 1.0.0 - Initial Release
      ReleaseNoteItem(
        id: 1,
        title: 'Employee Management',
        description: 'Add, update, and manage employee records with centralized information.',
        version: 'v1.0.0',
        versionName: 'Initial Release',
        date: 'June 05, 2026',
        category: 'Admin Panel',
        icon: Icons.people,
        bgColor: const Color(0xFF4CAF50),
        features: [
          'Add, update, and manage employee records',
          'Maintain centralized employee information',
          'View employee profiles and attendance history',
        ],
      ),
      ReleaseNoteItem(
        id: 2,
        title: 'Real-Time Employee Tracking',
        description: 'Monitor employee punch-in and punch-out activities in real time.',
        version: 'v1.0.0',
        versionName: 'Initial Release',
        date: 'June 05, 2026',
        category: 'Admin Panel',
        icon: Icons.location_on,
        bgColor: const Color(0xFF2196F3),
        features: [
          'Monitor punch-in and punch-out activities',
          'Track employee working status',
          'Live workforce visibility from admin dashboard',
        ],
      ),
      ReleaseNoteItem(
        id: 3,
        title: 'Attendance Monitoring',
        description: 'View daily, weekly, and monthly attendance reports.',
        version: 'v1.0.0',
        versionName: 'Initial Release',
        date: 'June 05, 2026',
        category: 'Admin Panel',
        icon: Icons.calendar_today,
        bgColor: const Color(0xFF9C27B0),
        features: [
          'Daily, weekly, and monthly attendance reports',
          'Track late arrivals and early departures',
          'Generate attendance summaries for payroll',
        ],
      ),
      ReleaseNoteItem(
        id: 4,
        title: 'Leave Management',
        description: 'Review employee leave requests and maintain complete history.',
        version: 'v1.0.0',
        versionName: 'Initial Release',
        date: 'June 05, 2026',
        category: 'Admin Panel',
        icon: Icons.beach_access,
        bgColor: const Color(0xFFFF9800),
        features: [
          'Review employee leave requests',
          'Approve or reject leave applications',
          'Maintain complete leave history and balances',
        ],
      ),
      ReleaseNoteItem(
        id: 5,
        title: 'Mobile Attendance Punching',
        description: 'Easy Punch In and Punch Out directly from mobile devices.',
        version: 'v1.0.0',
        versionName: 'Initial Release',
        date: 'June 05, 2026',
        category: 'Employee App',
        icon: Icons.fingerprint,
        bgColor: const Color(0xFFE91E63),
        features: [
          'Easy Punch In and Punch Out',
          'Accurate timestamp tracking',
          'User-friendly attendance process',
        ],
      ),
      ReleaseNoteItem(
        id: 6,
        title: 'Leave Application Module',
        description: 'Submit leave requests directly from mobile app.',
        version: 'v1.0.0',
        versionName: 'Initial Release',
        date: 'June 05, 2026',
        category: 'Employee App',
        icon: Icons.event_note,
        bgColor: const Color(0xFF795548),
        features: [
          'Submit leave requests from mobile',
          'Real-time approval status tracking',
          'View leave history and balance',
        ],
      ),
      // --- New Features Added ---
      ReleaseNoteItem(
        id: 7,
        title: 'Shift Reminders',
        description: 'Shift-based Punch In/Punch Out reminders with notifications 15 minutes before shift start and end times.',
        version: version101,
        versionName: versionName101,
        date: Platform.isAndroid ? 'June 15, 2026' : 'June 05, 2026',
        category: 'Both',
        icon: Icons.notifications_active,
        bgColor: const Color(0xFFF44336), // Red
        features: [
          'Shift-based Punch In/Punch Out reminders',
          'Notifications 15 minutes before shift',
        ],
      ),
      ReleaseNoteItem(
        id: 8,
        title: 'Location Tracking',
        description: 'Employee location tracking on the map based on shift timings, including timeline-wise location history.',
        version: version101,
        versionName: versionName101,
        date: Platform.isAndroid ? 'June 15, 2026' : 'June 05, 2026',
        category: 'Admin Panel',
        icon: Icons.map,
        bgColor: const Color(0xFF009688), // Teal
        features: [
          'Location tracking based on shift timings',
          'Timeline-wise location history on map',
        ],
      ),
      ReleaseNoteItem(
        id: 9,
        title: 'Admin Mode Switch',
        description: 'Admin Mode switch button for authorized users to directly move between Employee Mode and Admin Mode.',
        version: version101,
        versionName: versionName101,
        date: Platform.isAndroid ? 'June 15, 2026' : 'June 05, 2026',
        category: 'Both',
        icon: Icons.admin_panel_settings,
        bgColor: const Color(0xFF673AB7), // Deep Purple
        features: [
          'Admin Mode switch button',
          'Seamlessly toggle Employee/Admin modes',
        ],
      ),
      // --- v1.0.2 New Features Added ---
      ReleaseNoteItem(
        id: 10,
        title: 'App Updates & UI Changes',
        description: 'Mandatory app update system, new app icon, dark theme, and theme color changes.',
        version: version102,
        versionName: versionName102,
        date: Platform.isAndroid ? 'July 01, 2026' : 'June 05, 2026',
        category: 'Both',
        icon: Icons.system_update,
        bgColor: const Color(0xFFE91E63), // Pink
        features: [
          'Mandatory app update system with force update dialog',
          'App icon change and app theme colors change',
          'Improved overall performance, stability, and reliability',
        ],
      ),
      ReleaseNoteItem(
        id: 105,
        title: 'Full Dark Mode Experience',
        description: 'Enjoy a beautiful dark theme tailored for all modules to reduce eye strain.',
        version: version102,
        versionName: versionName102,
        date: Platform.isAndroid ? 'July 01, 2026' : 'June 05, 2026',
        category: 'Both',
        icon: Icons.dark_mode,
        bgColor: const Color(0xFF673AB7), // Deep Purple
        features: [
          'Full App Dark Mode Option Added',
          'Smart color adaptation across all screens',
          'Easy toggle from Settings to switch between Light and Dark mode',
        ],
      ),
      ReleaseNoteItem(
        id: 11,
        title: 'Location & Tracking Enhancements',
        description: 'Comprehensive employee location tracking and admin configurations.',
        version: version102,
        versionName: versionName102,
        date: Platform.isAndroid ? 'July 01, 2026' : 'June 05, 2026',
        category: 'Admin Panel',
        icon: Icons.location_history,
        bgColor: const Color(0xFF4CAF50), // Green
        features: [
          'Admin settings for location tracking & radius',
          'Location tracking from Punch In to Punch Out (background & closed states)',
          'Movement path tracking with map view',
          'Improved background location permission handling & validation',
        ],
      ),
      ReleaseNoteItem(
        id: 12,
        title: 'Payroll & Bug Fixes',
        description: 'Resolved issues related to payroll, payslips, and punch reminders.',
        version: version102,
        versionName: versionName102,
        date: Platform.isAndroid ? 'July 01, 2026' : 'June 05, 2026',
        category: 'Employee App',
        icon: Icons.bug_report,
        bgColor: const Color(0xFFFF9800), // Orange
        features: [
          'Fixed Payroll Summary upload, delete, and incorrect data display',
          'Resolved Payslip screen data display issue',
          'Fixed Punch In/Out reminder timing and notifications',
        ],
      ),
      ReleaseNoteItem(
        id: 13,
        title: 'Performance Improvements',
        description: 'Optimized major HR modules for faster loading and smoother performance.',
        version: Platform.isAndroid ? version102 : 'v1.0.1',
        versionName: Platform.isAndroid ? versionName102 : 'Bug Fixes & Improvements',
        date: Platform.isAndroid ? 'July 01, 2026' : 'July 02, 2026',
        category: 'Both',
        icon: Icons.speed,
        bgColor: const Color(0xFF2196F3),
        features: [
          'Improved Attendance screen performance',
          'Optimized Payroll Summary loading',
          'Enhanced Add Salary screen speed',
          'General performance improvements',
        ],
      ),

      ReleaseNoteItem(
        id: 14,
        title: 'UI & Experience Enhancements',
        description: 'Redesigned multiple screens with improved usability and visual consistency.',
        version: Platform.isAndroid ? version102 : 'v1.0.1',
        versionName: Platform.isAndroid ? versionName102 : 'Bug Fixes & Improvements',
        date: Platform.isAndroid ? 'July 01, 2026' : 'July 02, 2026',
        category: 'Both',
        icon: Icons.design_services,
        bgColor: const Color(0xFF9C27B0),
        features: [
          'Redesigned Settings screen',
          'Improved Punch In screen',
          'Enhanced Timeline View-In UI',
          'Updated widgets across the application',
          'Fixed SafeArea and AppBar display issues',
        ],
      ),
      ReleaseNoteItem(
        id: 15,
        title: 'Admin & Permission Updates',
        description: 'Improved permission handling and added new admin capabilities.',
        version: Platform.isAndroid ? version102 : 'v1.0.1',
        versionName: Platform.isAndroid ? versionName102 : 'Bug Fixes & Improvements',
        date: Platform.isAndroid ? 'July 01, 2026' : 'July 02, 2026',
        category: 'Both',
        icon: Icons.admin_panel_settings,
        bgColor: const Color(0xFF4CAF50),
        features: [
          'Improved permission request flow with custom dialogs',
          'Added Personal Information Edit for Admin users',
          'Added HRM introduction video on the Splash Screen',
          'General bug fixes and stability improvements',
        ],
      ),
      // --- v1.0.3 (Android) / v1.0.2 (iOS) New Features Added ---
      ReleaseNoteItem(
        id: 16,
        title: 'Admin Attendance Dashboard',
        description: 'Redesigned the Admin Attendance Dashboard and Attendance screens with improved layouts, action buttons, smoother scrolling, and better data visibility.',
        version: version103,
        versionName: versionName103,
        date: 'August 01, 2026',
        category: 'Admin Panel',
        icon: Icons.dashboard,
        bgColor: const Color(0xFF009688),
        features: [
          'Redesigned layouts with smoother scrolling',
          'Better data visibility and improved action buttons',
        ],
      ),
      ReleaseNoteItem(
        id: 17,
        title: 'Excel Attendance Reports',
        description: 'Added employee-wise and month-wise Excel attendance reports with present, absent, leave, punch timing, and designation-grouped data.',
        version: version103,
        versionName: versionName103,
        date: 'August 01, 2026',
        category: 'Admin Panel',
        icon: Icons.table_chart,
        bgColor: const Color(0xFF4CAF50),
        features: [
          'Employee-wise and month-wise Excel reports',
          'Includes punch timing, leave, present, absent data',
          'Designation-grouped data for better organization',
        ],
      ),
      ReleaseNoteItem(
        id: 18,
        title: 'Quick Attendance Access',
        description: 'Added quick access to view the current date’s employee attendance details directly from the attendance list.',
        version: version103,
        versionName: versionName103,
        date: 'August 01, 2026',
        category: 'Admin Panel',
        icon: Icons.access_time,
        bgColor: const Color(0xFF2196F3),
        features: [
          'View current date attendance details quickly',
          'Access directly from the attendance list',
        ],
      ),
      ReleaseNoteItem(
        id: 19,
        title: 'Leave Module Enhancements',
        description: 'Improved the Admin Leave module with a full-screen UI, default date selection, and complete leave management functionality.',
        version: version103,
        versionName: versionName103,
        date: 'August 01, 2026',
        category: 'Admin Panel',
        icon: Icons.beach_access,
        bgColor: const Color(0xFFFF9800),
        features: [
          'Full-screen UI for Leave management',
          'Default date selection support',
          'Complete end-to-end leave management',
        ],
      ),
      ReleaseNoteItem(
        id: 20,
        title: 'Employee Master Improvements',
        description: 'Redesigned the Employee Master screen with designation-wise filtering, category-based company search, and inactive employee removal.',
        version: version103,
        versionName: versionName103,
        date: 'August 01, 2026',
        category: 'Admin Panel',
        icon: Icons.people_alt,
        bgColor: const Color(0xFF673AB7),
        features: [
          'Designation-wise filtering',
          'Category-based company search',
          'Inactive employee removal from the list',
        ],
      ),
      ReleaseNoteItem(
        id: 21,
        title: 'Offline-First Caching',
        description: 'Implemented offline-first caching, instant loading, and silent background refresh across major Admin and Employee modules.',
        version: version103,
        versionName: versionName103,
        date: 'August 01, 2026',
        category: 'Both',
        icon: Icons.offline_bolt,
        bgColor: const Color(0xFFE91E63),
        features: [
          'Offline-first caching mechanism',
          'Instant loading capabilities',
          'Silent background refresh for major modules',
        ],
      ),
      ReleaseNoteItem(
        id: 22,
        title: 'Push Notifications',
        description: 'Added Firebase topic-based push notifications for announcements, leave approvals, rejections, creation, updates, and calendar leave actions on Android and iOS.',
        version: version103,
        versionName: versionName103,
        date: 'August 01, 2026',
        category: 'Both',
        icon: Icons.notifications_active,
        bgColor: const Color(0xFFF44336),
        features: [
          'Firebase topic-based push notifications',
          'Announcements, leave approvals, and updates',
          'Cross-platform support for Android and iOS',
        ],
      ),
      ReleaseNoteItem(
        id: 23,
        title: 'Optimizations & Bug Fixes',
        description: 'Improved the Contact Us page, fixed untranslated Employee Create/Edit text, and optimized overall navigation, loading, and app performance.',
        version: version103,
        versionName: versionName103,
        date: 'August 01, 2026',
        category: 'Both',
        icon: Icons.speed,
        bgColor: const Color(0xFF9C27B0),
        features: [
          'Contact Us page improvements',
          'Fixed untranslated texts',
          'Optimized navigation and loading performance',
        ],
      ),
      ReleaseNoteItem(
        id: 24,
        title: 'Punch In/Out Validation',
        description: 'Improved Punch In/Out with dynamic company-wise location and radius validation.',
        version: version104,
        versionName: versionName104,
        date: 'August 01, 2026',
        category: 'Both',
        icon: Icons.location_on,
        bgColor: const Color(0xFF00BCD4),
        features: [
          'Dynamic company-wise location validation',
          'Radius-based punch restriction',
        ],
      ),
      ReleaseNoteItem(
        id: 25,
        title: 'User Payroll Master',
        description: 'Added Payroll Master option on the user side.',
        version: version104,
        versionName: versionName104,
        date: 'August 01, 2026',
        category: 'Employee App',
        icon: Icons.payments,
        bgColor: const Color(0xFF795548),
        features: [
          'Added Payroll Master option on the user side',
        ],
      ),
      // --- v1.0.4 New Features Added ---
      ReleaseNoteItem(
        id: 26,
        title: 'Leaderboard Auto-Refresh & Audio Fixes',
        description: 'Added automatic refresh to the leaderboard when changing months, and fixed an issue where the app would pause background music (e.g. Spotify) on startup.',
        version: version104,
        versionName: versionName104,
        date: 'August 15, 2026',
        category: 'Both',
        icon: Icons.autorenew,
        bgColor: const Color(0xFF3F51B5),
        features: [
          'Leaderboard now auto-refreshes data when selecting a different month',
          'Splash screen video no longer interrupts other apps playing audio',
          'General performance optimizations',
        ],
      ),
      // --- v1.0.5 New Features Added ---
      ReleaseNoteItem(
        id: 27,
        title: 'Attendance & Leave Enhancements',
        description: 'Improved accuracy and better tracking for Attendance, Leaves, and Holidays.',
        version: version105,
        versionName: versionName105,
        date: 'September 15, 2026',
        category: 'Both',
        icon: Icons.event_available,
        bgColor: const Color(0xFF4CAF50), // Green
        features: [
          'Improved Attendance: More accurate Present, Absent, Leave, and Holiday status and counts.',
          'Better Leave & Holiday Tracking: Leave and Holiday records now display correctly, with improved leave count calculations.',
        ],
      ),
      ReleaseNoteItem(
        id: 28,
        title: 'Offline & Location Tracking',
        description: 'Robust offline support and improved location tracking capabilities.',
        version: version105,
        versionName: versionName105,
        date: 'September 15, 2026',
        category: 'Employee App',
        icon: Icons.location_on,
        bgColor: const Color(0xFF2196F3), // Blue
        features: [
          'Offline Punch Support: Punch In/Out works even without internet, with automatic synchronization when connectivity is restored.',
          'Smart Location Tracking: Improved background and offline location tracking with optimized data synchronization.',
        ],
      ),
      ReleaseNoteItem(
        id: 29,
        title: 'Smart Timeline & Map Experience',
        description: 'New features to view travel summaries, detect stops, and enjoy a cleaner map view.',
        version: version105,
        versionName: versionName105,
        date: 'September 15, 2026',
        category: 'Both',
        icon: Icons.map,
        bgColor: const Color(0xFFFF9800), // Orange
        features: [
          'Travel & Location Summary: View punch-session-wise travel distance, working duration, and movement details.',
          'Smart Stop Detection: Easily track important stops with stop count and stay duration.',
          'Improved Map Experience: Cleaner map view with Punch In, Punch Out, travel routes, and important stops.',
        ],
      ),
      if (Platform.isAndroid)
        ReleaseNoteItem(
          id: 30,
          title: 'New Punch Widget',
          description: 'You can now add the TAX HRM Punch Widget directly to your phone\'s Home Screen! Enjoy instant, 1-tap access to the Punch screen for faster and hassle-free attendance tracking.',
          version: version106,
          versionName: versionName106,
          date: 'September 19, 2026',
          category: 'Employee App',
          icon: Icons.widgets_rounded,
          bgColor: const Color(0xFF673AB7), // Deep Purple
          features: [
            'Add Punch Widget to Home Screen',
            'Instant 1-tap access to the Punch screen',
            'Minor performance improvements and bug fixes',
          ],
        ),
      // --- v1.0.7 New Features Added ---
      ReleaseNoteItem(
        id: 31,
        title: 'Visit Module',
        description: 'Added Visit management for both Admin and Users with location-based tracking and management.',
        version: version107,
        versionName: versionName107,
        date: 'October 08, 2026',
        category: 'Both',
        icon: Icons.location_on,
        bgColor: const Color(0xFFE91E63), // Pink
        features: [
          'Visit management for Admin and Users',
          'Location-based tracking and management',
        ],
      ),
      ReleaseNoteItem(
        id: 32,
        title: 'Face Punch',
        description: 'Added face verification for secure and faster Punch In/Out.',
        version: version107,
        versionName: versionName107,
        date: 'October 08, 2026',
        category: 'Employee App',
        icon: Icons.face,
        bgColor: const Color(0xFF2196F3), // Blue
        features: [
          'Face verification for secure Punch In/Out',
          'Faster and more accurate attendance',
        ],
      ),
      ReleaseNoteItem(
        id: 33,
        title: 'Timeline & Performance Improvements',
        description: 'Improved Timeline UI and overall app performance, along with bug fixes for a smoother experience.',
        version: version107,
        versionName: versionName107,
        date: 'October 08, 2026',
        category: 'Both',
        icon: Icons.speed,
        bgColor: const Color(0xFF4CAF50), // Green
        features: [
          'Improved Timeline UI for a clearer activity experience',
          'Improved overall app performance and responsiveness',
          'Fixed issues and made general improvements',
        ],
      ),
      // --- v1.0.8 New Features Added ---
      ReleaseNoteItem(
        id: 34,
        title: 'Redesigned Self Punch & Confirm Dialog',
        description: 'Redesigned Self Punch screen and Confirm Punch dialog with camera preview, location status, working hours, address, and remarks.',
        version: version108,
        versionName: versionName108,
        date: 'October 13, 2026',
        category: 'Employee App',
        icon: Icons.camera_alt,
        bgColor: const Color(0xFF2196F3),
        features: [
          'Redesigned the Self Punch Screen with camera preview, location status, working hours, check-in/check-out times, and location refresh functionality.',
          'Redesigned the Confirm Punch Dialog with photo preview, punch details, address, and remarks.',
        ],
      ),
      ReleaseNoteItem(
        id: 35,
        title: 'Home WorkType & Offline Punching',
        description: 'Enhanced Home WorkType to allow Punch In/Out from any location and added offline punch dialog.',
        version: version108,
        versionName: versionName108,
        date: 'October 13, 2026',
        category: 'Employee App',
        icon: Icons.home_work,
        bgColor: const Color(0xFF009688),
        features: [
          'Enhanced Home WorkType to allow Punch In/Out from any location.',
          'Added a No Internet Connection dialog for offline Punch In/Out.',
        ],
      ),
      ReleaseNoteItem(
        id: 36,
        title: 'Attendance & Leave Enhancements',
        description: 'Added a Remark field to the Attendance bottom sheet and improved Half-Day leave duration display.',
        version: version108,
        versionName: versionName108,
        date: 'October 13, 2026',
        category: 'Both',
        icon: Icons.event_note,
        bgColor: const Color(0xFF4CAF50),
        features: [
          'Added a Remark field to the Attendance bottom sheet.',
          'Improved Half-Day Leave Duration display.',
        ],
      ),
      ReleaseNoteItem(
        id: 37,
        title: 'Admin Mode & User Profile',
        description: 'Fixed Admin mode session persistence after app restart and improved profile image display.',
        version: version108,
        versionName: versionName108,
        date: 'October 13, 2026',
        category: 'Both',
        icon: Icons.admin_panel_settings,
        bgColor: const Color(0xFF673AB7),
        features: [
          'Fixed Admin mode session persistence after app restart.',
          'Improved profile image display for the logged-in user.',
        ],
      ),
      ReleaseNoteItem(
        id: 38,
        title: 'Location Permissions & Punch Reminders',
        description: 'Fixed repeated location dialogs, improved location permission handling, and fixed unnecessary punch reminders.',
        version: version108,
        versionName: versionName108,
        date: 'October 13, 2026',
        category: 'Both',
        icon: Icons.notifications_active,
        bgColor: const Color(0xFFFF9800),
        features: [
          'Fixed repeated location dialogs and improved location permission handling.',
          'Fixed unnecessary Punch In/Out reminder notifications.',
        ],
      ),
      // --- v1.0.9 New Features Added ---
      ReleaseNoteItem(
        id: 39,
        title: 'Face Verification & Liveness',
        description: 'Improved face verification accuracy, speed, and liveness detection.',
        version: version109,
        versionName: versionName109,
        date: 'October 21, 2026',
        category: 'Employee App',
        icon: Icons.face_retouching_natural_rounded,
        bgColor: const Color(0xFF2196F3),
        features: [
          'Improved face verification accuracy, speed, and liveness detection.',
        ],
      ),
      ReleaseNoteItem(
        id: 40,
        title: 'Face Registration & Matching',
        description: 'Enhanced face registration and matching across different lighting conditions.',
        version: version109,
        versionName: versionName109,
        date: 'October 21, 2026',
        category: 'Employee App',
        icon: Icons.camera_front_rounded,
        bgColor: const Color(0xFF00BCD4),
        features: [
          'Enhanced face registration and matching across different lighting conditions.',
        ],
      ),
      ReleaseNoteItem(
        id: 41,
        title: 'App Loading & Performance',
        description: 'Optimized app loading and overall performance.',
        version: version109,
        versionName: versionName109,
        date: 'October 21, 2026',
        category: 'Both',
        icon: Icons.bolt_rounded,
        bgColor: const Color(0xFFFF9800),
        features: [
          'Optimized app loading and overall performance.',
        ],
      ),
      ReleaseNoteItem(
        id: 42,
        title: 'Confirmation Dialog & Navigation',
        description: 'Improved confirmation dialog auto-close timing and bottom navigation UI.',
        version: version109,
        versionName: versionName109,
        date: 'October 21, 2026',
        category: 'Both',
        icon: Icons.touch_app_rounded,
        bgColor: const Color(0xFF673AB7),
        features: [
          'Improved confirmation dialog auto-close timing and bottom navigation UI.',
        ],
      ),
      ReleaseNoteItem(
        id: 43,
        title: 'Attendance Count Increment',
        description: 'Fixed attendance count increment issues.',
        version: version109,
        versionName: versionName109,
        date: 'October 21, 2026',
        category: 'Both',
        icon: Icons.event_available_rounded,
        bgColor: const Color(0xFF4CAF50),
        features: [
          'Fixed attendance count increment issues.',
        ],
      ),
      // --- v1.0.11 New Features Added ---
      ReleaseNoteItem(
        id: 44,
        title: 'Office-Area Punch Reliability',
        description: 'Fixed HRM office-area punch issues to ensure reliable Punch In/Out functionality.',
        version: version1011,
        versionName: versionName1011,
        date: 'November 03, 2026',
        category: 'Employee App',
        icon: Icons.location_on_rounded,
        bgColor: const Color(0xFF4CAF50),
        features: [
          'Fixed HRM office-area punch issues to ensure reliable Punch In/Out functionality.',
        ],
      ),
      ReleaseNoteItem(
        id: 45,
        title: 'Customizable Widget Themes',
        description: 'Added multiple customizable widget themes with user-friendly theme switching options.',
        version: version1011,
        versionName: versionName1011,
        date: 'November 03, 2026',
        category: 'Both',
        icon: Icons.widgets_rounded,
        bgColor: const Color(0xFF1864EC),
        features: [
          'Added multiple customizable widget themes with user-friendly theme switching options.',
        ],
      ),
      ReleaseNoteItem(
        id: 46,
        title: 'Face Punch & Verification Flow',
        description: 'Fixed face punch verification issues and improved the overall punching flow.',
        version: version1011,
        versionName: versionName1011,
        date: 'November 03, 2026',
        category: 'Employee App',
        icon: Icons.face_retouching_natural_rounded,
        bgColor: const Color(0xFF00BCD4),
        features: [
          'Fixed face punch verification issues and improved the overall punching flow.',
        ],
      ),
      // --- v1.0.12 New Features Added ---
      ReleaseNoteItem(
        id: 47,
        title: 'Leaderboard Accuracy Fixes',
        description: 'Fixed incorrect leaderboard counts to ensure accurate rankings and statistics.',
        version: version1012,
        versionName: versionName1012,
        date: 'November 27, 2026',
        category: 'Both',
        icon: Icons.leaderboard_rounded,
        bgColor: const Color(0xFF4CAF50),
        features: [
          'Fixed incorrect leaderboard counts to ensure accurate rankings and statistics.',
        ],
      ),
      ReleaseNoteItem(
        id: 48,
        title: 'App Performance Improvements',
        description: 'Improved app performance for a faster, smoother, and more reliable user experience.',
        version: version1012,
        versionName: versionName1012,
        date: 'November 27, 2026',
        category: 'Both',
        icon: Icons.speed_rounded,
        bgColor: const Color(0xFF2196F3),
        features: [
          'Improved app performance for a faster, smoother, and more reliable user experience.',
        ],
      ),
    ];

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
    Provider.of<InternetConnectionProvider>(context, listen: false).getAllConnectionData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      safeAreaBgAndTextColor(context);
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  List<ReleaseNoteItem> get _filteredReleaseNotes {
    if (_selectedVersion == 'All') {
      return releaseNotes;
    }
    return releaseNotes.where((item) => item.version == _selectedVersion).toList();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final checkInterNetConnection = Provider.of<InternetConnectionProvider>(context);
    
    if (checkInterNetConnection.connectionType == 0) {
      return const NoInternetViewPage();
    }
    
    return Scaffold(
        backgroundColor: ColorConst.scaffoldColor,
        appBar: showCustomeAppBar(
          whatsNewString,
          size,
          titleColors: ColorConst.appbarTextColor,
          iconsOntap: () {
            backScreen(context);
          },
        ),
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildVersionSelector(size),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_filteredReleaseNotes.isNotEmpty)
                        ..._buildGroupedReleaseNotes(size),
                      if (_filteredReleaseNotes.isEmpty)
                        _buildNoDataWidget(size),
                      _buildFooter(size),
                      SizedBox(height: size.height * 0.02),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  Widget _buildVersionSelector(Size size) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: size.height * 0.01),
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.02, vertical: size.height * 0.005),
      decoration: BoxDecoration(
        color: ColorConst.greyOpicityColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: versions.map((version) {
            final isSelected = _selectedVersion == version;
            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.01,
                vertical: size.height * 0.005,
              ),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedVersion = version;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.05,
                    vertical: size.height * 0.008,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? ColorConst.themeColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: ColorConst.themeColor.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Text(
                    version,
                    style: TextStyle(
                      fontSize: size.width * 0.032,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : ColorConst.textgrey,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  List<Widget> _buildGroupedReleaseNotes(Size size) {
    final Map<String, List<ReleaseNoteItem>> grouped = {};
    
    for (var item in _filteredReleaseNotes) {
      final key = '${item.version} - ${item.versionName}';
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(item);
    }

    final List<Widget> widgets = [];
    
    // Sort versions so the newest (e.g. v1.0.11) appears at the top
    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) {
        final verA = a.split(' - ').first;
        final verB = b.split(' - ').first;
        final idxA = versions.indexOf(verA);
        final idxB = versions.indexOf(verB);
        if (idxA != -1 && idxB != -1) return idxA.compareTo(idxB);
        return 0;
      });

    final sortedGrouped = <String, List<ReleaseNoteItem>>{};
    for (final k in sortedKeys) {
      sortedGrouped[k] = grouped[k]!;
    }

    sortedGrouped.forEach((versionKey, items) {
      final versionInfo = items.first;
      
      widgets.add(_buildVersionHeader(size, versionInfo.version, versionInfo.versionName, versionInfo.date));
      
      // Admin Panel Items
      final adminItems = items.where((item) => item.category == 'Admin Panel').toList();
      if (adminItems.isNotEmpty) {
        widgets.add(_buildSectionTitle(size, 'Admin Panel Features'));
        widgets.addAll(adminItems.map((item) => _buildReleaseNoteCard(size, item)).toList());
      }
      
      // Employee App Items
      final employeeItems = items.where((item) => item.category == 'Employee App').toList();
      if (employeeItems.isNotEmpty) {
        widgets.add(_buildSectionTitle(size, 'Employee App Features'));
        widgets.addAll(employeeItems.map((item) => _buildReleaseNoteCard(size, item)).toList());
      }
      
      // Both Category Items
      final bothItems = items.where((item) => item.category == 'Both').toList();
      if (bothItems.isNotEmpty) {
        widgets.add(_buildSectionTitle(size, 'General Updates'));
        widgets.addAll(bothItems.map((item) => _buildReleaseNoteCard(size, item)).toList());
      }
      
      widgets.add(SizedBox(height: size.height * 0.01));
    });
    
    return widgets;
  }

  Widget _buildVersionHeader(Size size, String version, String versionName, String date) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: size.height * 0.01),
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: size.height * 0.012),
      decoration: BoxDecoration(
        color: ColorConst.themeColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ColorConst.themeColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(size.width * 0.015),
            decoration: BoxDecoration(
              color: ColorConst.themeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.bookmark_rounded,
              size: size.width * 0.04,
              color: ColorConst.themeColor,
            ),
          ),
          SizedBox(width: size.width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  version,
                  style: TextStyle(
                    fontSize: size.width * 0.036,
                    fontWeight: FontWeight.bold,
                    color: ColorConst.themeColor,
                  ),
                ),
                Text(
                  versionName,
                  style: TextStyle(
                    fontSize: size.width * 0.026,
                    color: ColorConst.textgrey,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: size.width * 0.03, vertical: size.height * 0.005),
            decoration: BoxDecoration(
              color: ColorConst.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: ColorConst.textBorder,
              ),
            ),
            child: Text(
              date,
              style: TextStyle(
                fontSize: size.width * 0.024,
                fontWeight: FontWeight.w600,
                color: ColorConst.textgrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(Size size, String title) {
    return Container(
      margin: EdgeInsets.only(
        left: size.width * 0.04,
        right: size.width * 0.04,
        top: size.height * 0.02,
        bottom: size.height * 0.008,
      ),
      child: Row(
        children: [
          Container(
            width: size.width * 0.012,
            height: size.height * 0.022,
            decoration: BoxDecoration(
              color: ColorConst.themeColor,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          SizedBox(width: size.width * 0.03),
          Text(
            title,
            style: TextStyle(
              fontSize: size.width * 0.034,
              fontWeight: FontWeight.bold,
              color: ColorConst.otpTitleColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReleaseNoteCard(Size size, ReleaseNoteItem item) {
    final accentColor = ColorConst.themeColor;
    
    return GestureDetector(
      onTap: () {
        _showDetailsDialog(context, size, item);
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: size.height * 0.006),
        decoration: BoxDecoration(
          color: ColorConst.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ColorConst.textBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(size.width * 0.04),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: size.width * 0.12,
                height: size.width * 0.12,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  item.icon,
                  size: size.width * 0.055,
                  color: accentColor,
                ),
              ),
              SizedBox(width: size.width * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: size.width * 0.036,
                        fontWeight: FontWeight.bold,
                        color: ColorConst.otpTitleColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.description,
                      style: TextStyle(
                        fontSize: size.width * 0.028,
                        color: ColorConst.textgrey,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.version,
                            style: TextStyle(
                              fontSize: size.width * 0.022,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: ColorConst.greyOpicityColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.category,
                            style: TextStyle(
                              fontSize: size.width * 0.022,
                              fontWeight: FontWeight.w600,
                              color: ColorConst.textgrey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: size.width * 0.035,
                color: ColorConst.textgrey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoDataWidget(Size size) {
    return Container(
      margin: EdgeInsets.all(size.width * 0.04),
      padding: EdgeInsets.all(size.height * 0.05),
      decoration: BoxDecoration(
        color: ColorConst.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            Icons.info_outline,
            size: size.width * 0.1,
            color: ColorConst.textgrey,
          ),
          const SizedBox(height: 16),
          Text(
            'No release notes found',
            style: TextStyle(
              fontSize: size.width * 0.04,
              fontWeight: FontWeight.w600,
              color: ColorConst.otpTitleColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select a different version to view release notes',
            style: TextStyle(
              fontSize: size.width * 0.03,
              color: ColorConst.textgrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(Size size) {
    return Container(
      margin: EdgeInsets.all(size.width * 0.04),
      padding: EdgeInsets.symmetric(vertical: size.height * 0.02),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.favorite,
              color: ColorConst.themeColor.withOpacity(0.5),
              size: size.width * 0.06,
            ),
            const SizedBox(height: 8),
            Text(
              'Thank you for choosing our Attendance Punching Application',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: size.width * 0.028,
                color: ColorConst.textgrey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'We remain committed to continuous improvement',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: size.width * 0.025,
                color: ColorConst.textgrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailsDialog(BuildContext context, Size size, ReleaseNoteItem item) {
    final accentColor = ColorConst.themeColor;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            width: size.width * 0.85,
            constraints: BoxConstraints(
              maxHeight: size.height * 0.75,
            ),
            padding: EdgeInsets.all(size.width * 0.05),
            decoration: BoxDecoration(
              color: ColorConst.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(size.width * 0.04),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item.icon,
                      size: size.width * 0.1,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: size.width * 0.042,
                      fontWeight: FontWeight.bold,
                      color: ColorConst.otpTitleColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${item.version} • ${item.versionName}',
                      style: TextStyle(
                        fontSize: size.width * 0.026,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    item.description,
                    style: TextStyle(
                      fontSize: size.width * 0.03,
                      color: ColorConst.textgrey,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  if (item.features.isNotEmpty) ...[
                    const Divider(),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Key Details:',
                        style: TextStyle(
                          fontSize: size.width * 0.032,
                          fontWeight: FontWeight.bold,
                          color: ColorConst.otpTitleColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...item.features.map((feature) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: size.width * 0.04,
                              color: accentColor,
                            ),
                            SizedBox(width: size.width * 0.025),
                            Expanded(
                              child: Text(
                                feature,
                                style: TextStyle(
                                  fontSize: size.width * 0.028,
                                  color: ColorConst.textgrey,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorConst.themeColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Got it',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: size.width * 0.035,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class ReleaseNoteItem {
  final int id;
  final String title;
  final String description;
  final String version;
  final String versionName;
  final String date;
  final String category;
  final IconData icon;
  final Color bgColor;
  final List<String> features;

  ReleaseNoteItem({
    required this.id,
    required this.title,
    required this.description,
    required this.version,
    required this.versionName,
    required this.date,
    required this.category,
    required this.icon,
    required this.bgColor,
    this.features = const [],
  });
}
