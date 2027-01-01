// Yousef (Task 1) | Screens 7, 19–21 | Widgets pp. 18, 30–32 | Firebase pp. 2, 4 | Sign in, register, sign out, reset passwords and read role claims.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'notification_service.dart';
import '../models/app_user.dart';
import '../models/user_role.dart';
import 'user_service.dart';
import '../core/utils/initials.dart';
class AuthService
{
  //Firebase Authentication
  final FirebaseAuth auth = FirebaseAuth.instance;
  //User Service
  final UserService userService = UserService();
  //Notification Service
  final NotificationService notificationService = NotificationService();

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

  //Sign Out Section
  
  //sign out
  Future<void> signOut() async
  {
    try
    {
      //Remove Device Token and Stop Listeners
      await notificationService.removeToken()
          .timeout(const Duration(seconds: 5));
    }
    catch(error)
    {
      debugPrint('Unable to remove notification token');
    }
    finally
    {
      //Clear Device Reference
      notificationService.device = null;

      //Sign Out From Firebase
      await auth.signOut();
    }
  }


  // هون قبل ما اليوزر يعمل تسجيل خروج
  // بنحذف تسجيل الجهاز من حسابه بالفايربيس
  // وبنوقف استقبال الاشعارات

  // واذا صار مشكلة بحذف التوكن
  // ما بدنا نمنع اليوزر من تسجيل الخروج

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

    //Check if user is signed in
    if(user == null)
    {
      return null;
    }

    //Get Firebase Authentication claims
    final token = await user.getIdTokenResult(true);

    final role = token.claims?['role'];

    //Get user profile from Firestore
    final document = await userService.users
        .doc(user.uid)
        .get();

    final data = document.data();

    //Check account status
    if(data == null || data['active'] != true)
    {
      return null;
    }

    //Manager and Mechanic
    if(role == 'manager' || role == 'mechanic')
    {
      if(data['role'] == role)
      {
        return role as String;
      }

      return null;
    }

    //Customer
    if((role == null || role == 'customer') &&
        data['role'] == 'customer')
    {
      return 'customer';
    }

    return null;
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