// Yousef (Task 1) | Screens 1, 7–9, 12, 19, 21 | Widgets pp. 11, 18–20, 23, 30, 32 | Firebase pp. 4, 10–11 | Read and update profiles, list mechanics and call the account function. | Shared with Joanne, Member 3

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../models/user_role.dart';


class UserService
{
  //Firebase
  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth auth =
      FirebaseAuth.instance;

  //Users Collection
  CollectionReference<Map<String, dynamic>> get users
  {
    return firestore.collection('users');
  }

  //Get Current User ID
  String get currentUserId
  {
    final user = auth.currentUser;

    if(user == null)
    {
      throw StateError('No user is signed in');
    }

    return user.uid;
  }

  //Create Customer Profile
  Future<void> createCustomer(
    AppUser user, {
    required bool termsAccepted,
  }) async
  {
    if(user.uid != currentUserId ||
       user.role != UserRole.customer)
    {
      throw StateError('Invalid customer account');
    }

    if(!termsAccepted)
    {
      throw StateError('Terms must be accepted');
    }

    final document = users.doc(user.uid);

    await firestore.runTransaction((transaction) async
    {
      final snapshot = await transaction.get(document);

      if(snapshot.exists)
      {
        throw StateError('Customer profile already exists');
      }

      transaction.set(
        document,
        {
          ...user.toMap(),
          'role': 'customer',
          'active': true,
          'createdAt': FieldValue.serverTimestamp(),
          'termsAcceptedAt': FieldValue.serverTimestamp(),
        },
      );
    });
  }

  //Get User Information
  Future<AppUser?> getUser(String uid) async
  {
    final document = await users.doc(uid).get();

    if(!document.exists)
    {
      return null;
    }

    return AppUser.fromMap(
      document.id,
      document.data()!,
    );
  }

  //Get Current User Profile
  Future<AppUser?> getCurrentUser() async
  {
    return getUser(currentUserId);
  }

  //Listen to User Profile Changes
  Stream<AppUser?> getUserStream(String uid)
  {
    return users.doc(uid).snapshots().map((document)
    {
      if(!document.exists)
      {
        return null;
      }

      return AppUser.fromMap(
        document.id,
        document.data()!,
      );
    });
  }

  //Update Profile Information
  Future<void> updateProfile(
    String fullName,
    String phone,
    String initials,
  ) async
  {
    await users.doc(currentUserId).update(
      {
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'initials': initials,
      },
    );
  }

  //Get All Mechanics
  Future<List<AppUser>> getMechanics() async
  {
    final result = await users
        .where('role', isEqualTo: 'mechanic')
        .get();

    return result.docs.map((document)
    {
      return AppUser.fromMap(
        document.id,
        document.data(),
      );
    }).toList();
  }

  //Get Active Mechanics
  Future<List<AppUser>> getActiveMechanics() async
  {
    final result = await users
        .where('role', isEqualTo: 'mechanic')
        .where('active', isEqualTo: true)
        .get();

    return result.docs.map((document)
    {
      return AppUser.fromMap(
        document.id,
        document.data(),
      );
    }).toList();
  }

  //Update Notifications
  Future<void> updateNotifications(bool value) async
  {
    await users.doc(currentUserId).update(
      {
        'notificationsOn': value,
      },
    );
  }

  //Update Navigation Application
  Future<void> updateNavigationApp(String app) async
  {
    await users.doc(currentUserId).update(
      {
        'navigationApp': app,
      },
    );
  }
}