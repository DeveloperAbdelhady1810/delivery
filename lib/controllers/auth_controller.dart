import 'package:flutter/material.dart';
import '../models/auth_user.dart';
import '../repositories/auth_repository.dart';

class AuthController extends ChangeNotifier {
  final AuthRepository _repo;

  AuthUser? _user;
  bool _initializing = true;

  AuthController(this._repo);

  AuthUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get initializing => _initializing;

  Future<void> init() async {
    _user = await _repo.getCurrentUser();
    _initializing = false;
    notifyListeners();
  }

  Future<void> login(String phone, String password) async {
    final u = await _repo.login(phone: phone, password: password);
    _user = u;
    notifyListeners();
  }

  Future<void> logout() async {
    await _repo.logout();
    _user = null;
    notifyListeners();
  }
}

