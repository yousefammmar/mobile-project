// Yousef (Task 1) | Screens 7, 19–21 | Widgets pp. 18, 30–32 | Firebase pp. 2, 4 | Sign in, register, sign out, reset passwords and read role claims.

import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../models/user_role.dart';
import 'user_service.dart';
class AuthService
{
  final FirebaseAuth auth = FirebaseAuth.instance;

  //Current User
  User? get currentUser => auth.currentUser;

  //Check authentication state
  Stream<User?> get authStateChanges
  {
    return auth.authStateChanges();
  }

  //Sign In
  Future<User?> signIn(String email, String password) async
  {
    UserCredential userCredential =
        await auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );

    return userCredential.user;
  }

  //Sign Out
  Future<void> signOut() async
  {
    await auth.signOut();
  }

  //Forgot Password
  Future<void> resetPassword(String email) async
  {
    await auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  //Get User Role
  Future<String?> getUserRole() async
  {
    User? user = auth.currentUser;

    if(user == null)
    {
      return null;
    }

    final token = await user.getIdTokenResult(true);

    return token.claims?['role'] as String?;
  }
}