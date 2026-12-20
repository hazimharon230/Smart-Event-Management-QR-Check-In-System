import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

class SessionService extends ChangeNotifier {
  SessionService._();

  static final SessionService instance = SessionService._();

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  void signIn(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  void signOut() {
    _currentUser = null;
    notifyListeners();
  }
}
