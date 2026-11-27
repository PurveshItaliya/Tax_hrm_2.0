import 'package:flutter_test/flutter_test.dart';
import 'package:tax_hrm/models/ai_chat_models.dart';
import 'package:tax_hrm/models/fixeddat.dart';
import 'package:tax_hrm/repositories/ai_chat_repository.dart';

void main() {
  group('AiChatRepository Session & User Isolation Tests', () {
    setUp(() {
      AiChatRepository.clearAllSessionCache();
      curentUser = null;
      selectedcurentcompany = null;
    });

    test('Messages are strictly isolated between Admin and User sessions', () {
      final repo = AiChatRepository();

      // 1. Simulate Admin Session
      curentUser = {
        'Id': 101,
        'Role': 'Admin',
        'CompanyId': 267,
        'UserName': 'AdminUser',
      };

      final adminMsg = AiChatMessage(
        id: 'msg_admin_1',
        text: 'Admin secret query',
        isUser: true,
        timestamp: DateTime.now(),
      );
      repo.cacheMessage(adminMsg);

      expect(repo.getCachedMessages().length, 1);
      expect(repo.getCachedMessages().first.text, 'Admin secret query');

      // 2. Switch to User Session (same employee switching role or new user login)
      curentUser = {
        'Id': 101,
        'Role': 'User',
        'CompanyId': 267,
        'UserName': 'AdminUser',
      };

      // User must NOT see Admin's messages
      expect(repo.getCachedMessages().isEmpty, true);

      // Add User message
      final userMsg = AiChatMessage(
        id: 'msg_user_1',
        text: 'User leave inquiry',
        isUser: true,
        timestamp: DateTime.now(),
      );
      repo.cacheMessage(userMsg);

      expect(repo.getCachedMessages().length, 1);
      expect(repo.getCachedMessages().first.text, 'User leave inquiry');

      // 3. Switch back to Admin Session
      curentUser = {
        'Id': 101,
        'Role': 'Admin',
        'CompanyId': 267,
        'UserName': 'AdminUser',
      };

      // Admin sees Admin's messages, NOT User's messages
      expect(repo.getCachedMessages().length, 1);
      expect(repo.getCachedMessages().first.text, 'Admin secret query');
    });

    test('Different User IDs are strictly isolated', () {
      final repo = AiChatRepository();

      curentUser = {
        'Id': 201,
        'Role': 'User',
        'CompanyId': 100,
        'UserName': 'EmployeeOne',
      };

      repo.cacheMessage(AiChatMessage(
        id: 'msg_1',
        text: 'Message for User 201',
        isUser: true,
        timestamp: DateTime.now(),
      ));

      expect(repo.getCachedMessages().length, 1);

      // Switch to User 202
      curentUser = {
        'Id': 202,
        'Role': 'User',
        'CompanyId': 100,
        'UserName': 'EmployeeTwo',
      };

      expect(repo.getCachedMessages().isEmpty, true);
    });

    test('clearAllSessionCache wipes all stored messages across all users', () {
      final repo = AiChatRepository();

      curentUser = {'Id': 1, 'Role': 'Admin', 'CompanyId': 10};
      repo.cacheMessage(AiChatMessage(id: '1', text: 'Hi', isUser: true, timestamp: DateTime.now()));

      curentUser = {'Id': 2, 'Role': 'User', 'CompanyId': 10};
      repo.cacheMessage(AiChatMessage(id: '2', text: 'Hello', isUser: true, timestamp: DateTime.now()));

      AiChatRepository.clearAllSessionCache();

      curentUser = {'Id': 1, 'Role': 'Admin', 'CompanyId': 10};
      expect(repo.getCachedMessages().isEmpty, true);

      curentUser = {'Id': 2, 'Role': 'User', 'CompanyId': 10};
      expect(repo.getCachedMessages().isEmpty, true);
    });
  });
}
