// Yousef (Task 1) | Screens 7, 19–21 | Widgets pp. 18, 30–32 | Firebase pp. 2, 4 | Sign in, register, sign out, reset passwords and read role claims.

import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../models/user_role.dart';
import 'user_service.dart';
import '../core/utils/initials.dart';
class AuthService
{
  final FirebaseAuth auth = FirebaseAuth.instance;

  final UserService userService = UserService();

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
  //Sign Up
  Future<void> signUp
  ({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required bool termsAccepted,
  }) async
  {
    //Check Terms
    if(!termsAccepted)
    {
      throw StateError('Please accept the terms');
    }

    //Create Firebase Authentication Account
    UserCredential userCredential =
        await auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );

    //Get Firebase User
    User user = userCredential.user!;

    try
    {
      //Create Customer Object
      AppUser customer = AppUser
      (
        uid: user.uid,
        fullName: fullName.trim(),
        email: user.email!,
        phone: phone,
        initials: Initials.generate(fullName),
        role: UserRole.customer,
        active: true,
        notificationsOn: true,
      );

      //Save Customer in Firestore
      await userService.createCustomer(
        customer,
        termsAccepted: termsAccepted,
      );
    }
    catch(error)
    {
      //Account exists, but the profile was not saved
      await auth.signOut();

      throw StateError(
        'Account created, but profile setup failed. '
        'Please contact support.',
      );
    }

    //Return to Sign In after registration
    await auth.signOut();
  }
}