import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;

  User? get user => _user;
  bool get isAuthenticated => _user != null;

  AuthService() {
    _auth.authStateChanges().listen((User? newUser) {
      _user = newUser;
      notifyListeners();
    });
  }

  Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      throw Exception(_traduzirErro(e.toString()));
    }
  }

  Future<void> cadastrar(String email, String password, String nome) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      await cred.user?.updateDisplayName(nome); 
    } catch (e) {
      throw Exception(_traduzirErro(e.toString()));
    }
  }

  Future<void> recuperarSenha(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception(_traduzirErro(e.toString()));
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  String _traduzirErro(String erro) {
    if (erro.contains('user-not-found') || erro.contains('invalid-credential')) return 'E-mail ou senha incorretos.';
    if (erro.contains('email-already-in-use')) return 'Este e-mail já está cadastrado.';
    if (erro.contains('weak-password')) return 'A senha deve ter pelo menos 6 caracteres.';
    if (erro.contains('invalid-email')) return 'O formato do e-mail é inválido.';
    return 'Ocorreu um erro inesperado. Tente novamente.';
  }
}