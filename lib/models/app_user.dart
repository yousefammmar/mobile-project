// Yousef (Task 1) | Screens 1, 7–9, 12, 19–21 | Widgets pp. 11, 18–20, 23, 30–32 (users pp. 33, 37) | Firebase p. 4 | User identity, role, preferences and mechanic availability. | Shared with Joanne, Member 3

import 'user_role.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class AppUser
{
  //User Information
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String initials;
  final UserRole role;

  //Account Settings
  final bool active;
  final bool notificationsOn;

  //Mechanic Information
  final String? navigationApp;
  final String? offUntil;

  //Timestamps
  final Timestamp? createdAt;
  final Timestamp? termsAcceptedAt;

  //Constructor
  AppUser
  ({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.initials,
    required this.role,
    this.active = true,
    this.notificationsOn = true,
    this.navigationApp,
    this.offUntil,
    this.createdAt,
    this.termsAcceptedAt,
  });

  //Convert Firestore Data to AppUser
  factory AppUser.fromMap(
    String uid,
    Map<String, dynamic> data,
  )
  {
    final role = UserRole.fromString(data['role']);

    if(role == null)
    {
      throw FormatException('Invalid user role');
    }

    return AppUser
    (
      uid: uid,
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      initials: data['initials'] ?? '',
      role: role,

      active: data['active'] ?? true,
      notificationsOn: data['notificationsOn'] ?? true,

      navigationApp: data['navigationApp'],
      offUntil: data['offUntil'],

      createdAt: data['createdAt'],
      termsAcceptedAt: data['termsAcceptedAt'],
    );
  }

  //Convert AppUser to Firestore Data
  Map<String, dynamic> toMap()
  {
    return
    {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'initials': initials,
      'role': role.name,

      'active': active,
      'notificationsOn': notificationsOn,

      if(role == UserRole.mechanic)
        'navigationApp': navigationApp,

      if(role == UserRole.mechanic)
        'offUntil': offUntil,

      if(createdAt != null)
        'createdAt': createdAt,

      if(termsAcceptedAt != null)
        'termsAcceptedAt': termsAcceptedAt,
    };
  }
}