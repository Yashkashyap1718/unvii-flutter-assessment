import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:user_listing_app/main.dart';
import 'package:user_listing_app/models/user_model.dart';
import 'package:user_listing_app/providers/user_provider.dart';
import 'package:user_listing_app/services/api_service.dart';

const List<Map<String, dynamic>> _sampleUsersJson = [
  {
    'id': 1,
    'name': 'Leanne Graham',
    'username': 'Bret',
    'email': 'Sincere@april.biz',
    'address': {
      'street': 'Kulas Light',
      'suite': 'Apt. 556',
      'city': 'Gwenborough',
      'zipcode': '92998-3874',
    },
    'phone': '1-770-736-8031 x56442',
    'website': 'hildegard.org',
    'company': {
      'name': 'Romaguera-Crona',
      'catchPhrase': 'Multi-layered client-server neural-net',
      'bs': 'harness real-time e-markets',
    },
  },
  {
    'id': 2,
    'name': 'Ervin Howell',
    'username': 'Antonette',
    'email': 'Shanna@melissa.tv',
    'address': {
      'street': 'Victor Plains',
      'suite': 'Suite 879',
      'city': 'Wisokyburgh',
      'zipcode': '90566-7771',
    },
    'phone': '010-692-6593 x09125',
    'website': 'anastasia.net',
    'company': {
      'name': 'Deckow-Crist',
      'catchPhrase': 'Proactive didactic contingency',
      'bs': 'synergize scalable supply-chains',
    },
  },
];

void main() {
  group('UserModel', () {
    test('parses valid JSON and builds initials', () {
      final user = UserModel.fromJson(_sampleUsersJson.first);

      expect(user.id, 1);
      expect(user.name, 'Leanne Graham');
      expect(user.username, 'Bret');
      expect(user.email, 'Sincere@april.biz');
      expect(user.phone, '1-770-736-8031 x56442');
      expect(user.website, 'hildegard.org');
      expect(user.address.street, 'Kulas Light');
      expect(user.address.suite, 'Apt. 556');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.zipcode, '92998-3874');
      expect(user.company.name, 'Romaguera-Crona');
      expect(user.initials, 'LG');
    });

    test('throws FormatException on invalid JSON', () {
      expect(
        () => UserModel.fromJson({'id': 'bad'}),
        throwsFormatException,
      );
    });
  });

  group('ApiService', () {
    test('returns list of users on HTTP 200', () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode(_sampleUsersJson), 200),
      );
      final service = ApiService(client: client);

      final users = await service.fetchUsers();

      expect(users, hasLength(2));
      expect(users.first.name, 'Leanne Graham');
    });

    test('throws ApiException on non-200 status code', () async {
      final client = MockClient((_) async => http.Response('Not found', 404));
      final service = ApiService(client: client);

      expect(
        service.fetchUsers(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'code', 404)),
      );
    });

    test('throws ApiException on malformed JSON', () async {
      final client = MockClient((_) async => http.Response('{invalid', 200));
      final service = ApiService(client: client);

      expect(service.fetchUsers(), throwsA(isA<ApiException>()));
    });
  });

  group('UserProvider', () {
    test('fetches only once and filters locally without API calls', () async {
      var requestCount = 0;
      final client = MockClient((_) async {
        requestCount++;
        return http.Response(jsonEncode(_sampleUsersJson), 200);
      });
      final provider = UserProvider(apiService: ApiService(client: client));

      await provider.fetchUsers();
      await provider.fetchUsers();

      expect(requestCount, 1);
      expect(provider.status, UserStatus.loaded);
      expect(provider.filteredUsers, hasLength(2));

      provider.updateSearchQuery('leanne');
      expect(requestCount, 1);
      expect(provider.filteredUsers.map((u) => u.name), ['Leanne Graham']);

      provider.updateSearchQuery('NONEXISTENT');
      expect(provider.filteredUsers, isEmpty);

      provider.clearSearch();
      expect(provider.filteredUsers, hasLength(2));
    });
  });

  group('Widget Tests', () {
    testWidgets('shows loading indicator then user list, filters, and navigates',
        (tester) async {
      final completer = Completer<http.Response>();
      final client = MockClient((_) => completer.future);
      final provider = UserProvider(apiService: ApiService(client: client));

      await tester.pumpWidget(UserListingApp(userProvider: provider));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(http.Response(jsonEncode(_sampleUsersJson), 200));
      await tester.pumpAndSettle();

      expect(find.text('Leanne Graham'), findsOneWidget);
      expect(find.text('Ervin Howell'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'ervin');
      await tester.pump();

      expect(find.text('Ervin Howell'), findsOneWidget);
      expect(find.text('Leanne Graham'), findsNothing);

      await tester.tap(find.text('Ervin Howell'));
      await tester.pumpAndSettle();

      expect(find.text('User Details'), findsOneWidget);
      expect(find.text('@Antonette'), findsWidgets);
      expect(find.text('anastasia.net'), findsOneWidget);
      expect(find.text('Victor Plains'), findsOneWidget);
      expect(find.text('Suite 879'), findsOneWidget);
      expect(find.text('Wisokyburgh'), findsOneWidget);
      expect(find.text('90566-7771'), findsOneWidget);
      expect(find.text('Deckow-Crist'), findsWidgets);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Users'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();

      expect(find.text('No matching users'), findsOneWidget);
      await tester.tap(find.text('Clear search'));
      await tester.pump();

      expect(find.text('Leanne Graham'), findsOneWidget);
      expect(find.text('Ervin Howell'), findsOneWidget);
    });

    testWidgets('shows error state and recovers on Retry tap', (tester) async {
      var attempt = 0;
      final client = MockClient((_) async {
        attempt++;
        if (attempt == 1) {
          return http.Response('Server Error', 500);
        }
        return http.Response(jsonEncode(_sampleUsersJson), 200);
      });
      final provider = UserProvider(apiService: ApiService(client: client));

      await tester.pumpWidget(UserListingApp(userProvider: provider));
      await tester.pumpAndSettle();

      expect(find.text('Unable to load users'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(attempt, 2);
      expect(find.text('Leanne Graham'), findsOneWidget);
    });
  });
}
