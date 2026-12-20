import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../organizer/organizer_home_page.dart';
import '../services/session_service.dart';
import '../ui/event_home_page.dart';
import 'login_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<void> _initialization = DatabaseHelper.instance.database;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not open the local database: ${snapshot.error}'),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return AnimatedBuilder(
          animation: SessionService.instance,
          builder: (context, _) {
            final user = SessionService.instance.currentUser;
            if (user == null) return const LoginPage();
            if (user.role == 'organizer') {
              return OrganizerHomePage(user: user);
            }
            return EventHomePage(user: user);
          },
        );
      },
    );
  }
}
