// Member 4 (Task 4) | Screens 2, 7, 9, 15–16, 19 | Widgets pp. 12–13, 18, 20, 26–27, 30 | Firebase pp. 5, 11 | Request permission, store device tokens and listen for updates. | Shared with Yousef, Joanne, Member 3

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

// _______________ IMPORTS _______________


class NotificationService
{
  //Firebase
  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth auth =
      FirebaseAuth.instance;

  final FirebaseMessaging messaging =
      FirebaseMessaging.instance;


  //Variables
  StreamSubscription<String>? tokenSubscription;

  StreamSubscription<RemoteMessage>?
      notificationSubscription;

  DocumentReference<Map<String, dynamic>>? device;


  // GET USER SECTION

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


  //Devices Collection
  CollectionReference<Map<String, dynamic>> get devices
  {
    return firestore
        .collection('users')
        .doc(currentUserId)
        .collection('devices');
  }


  // كل يوزر ممكن يكون فاتح حسابه من اكثر من جهاز
  // عشان هيك بنخزن الاجهزة داخل collection
  // خاصة بكل يوزر


  // PERMISSION SECTION

  //Request Notification Permission
  Future<bool> requestPermission() async
  {
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    return settings.authorizationStatus ==
        AuthorizationStatus.authorized ||
        settings.authorizationStatus ==
        AuthorizationStatus.provisional;
  }


  // TOKEN SECTION

  //Get Device Token
  Future<String?> getToken() async
  {
    return await messaging.getToken();
  }


  //Save Device Token
  Future<void> saveToken(String token) async
  {
    //Check Token
    if(token.trim().isEmpty)
    {
      return;
    }

    final uid = currentUserId;

    //Check if Device Already Exists
    if(device == null)
    {
      final snapshot = await devices
          .where('token', isEqualTo: token)
          .limit(1)
          .get();

      if(auth.currentUser?.uid != uid)
      {
        return;
      }

      if(snapshot.docs.isNotEmpty)
      {
        device = snapshot.docs.first.reference;
      }
      else
      {
        device = devices.doc();
      }
    }

    //Save Device Information
    await device!.set(
    {
      'token': token,

      'platform':
          defaultTargetPlatform == TargetPlatform.iOS
              ? 'ios'
              : 'android',

      'updatedAt': FieldValue.serverTimestamp(),
    });
  }


  // التوكن هو عبارة عن معرف للجهاز
  // الفايربيس بستخدمه عشان يعرف
  // على اي جهاز بده يبعث الاشعار


  // TOKEN REFRESH SECTION

  //Listen to Token Changes
  void listenToTokenChanges()
  {
    tokenSubscription?.cancel();

    tokenSubscription =
        messaging.onTokenRefresh.listen((token) async
    {
      try
      {
        if(auth.currentUser != null)
        {
          await saveToken(token);
        }
      }
      catch(error)
      {
        debugPrint('Unable to update device token');
      }
    });
  }
  // مرات الفايربيس بغير التوكن لحاله
  // عشان هيك بنراقب التغييرات
  // وبنحدث التوكن الموجود بالداتابيس
  // NOTIFICATION SECTION
  //Listen to Incoming Notifications
  void listenToNotifications(
    void Function(RemoteMessage message) onReceived,
  )
  {
    notificationSubscription?.cancel();
    notificationSubscription =
        FirebaseMessaging.onMessage.listen((message)
    {
      onReceived(message);
    });
  }
  // INITIALIZATION SECTION
  //Initialize Notifications
  Future<bool> initialize() async
  {
    try
    {
      //Check User
      if(auth.currentUser == null)
      {
        return false;
      }
      //Check Platform
      if(kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
          defaultTargetPlatform != TargetPlatform.iOS))
      {
        return false;
      }
      //Request Permission
      final allowed = await requestPermission();
      if(!allowed)
      {
        return false;
      }
      //Listen to Token Changes
      listenToTokenChanges();
      //Get Token
      final token = await getToken();
      if(token == null)
      {
        return false;
      }
      //Save Token
      await saveToken(token);
      return true;
    }
    catch(error)
    {
      debugPrint('Unable to initialize notifications');
      return false;
    }
  }
  // DELETE SECTION
  //Remove Device Token Before Sign Out
  Future<void> removeToken() async
  {
    await dispose();
    if(device != null)
    {
      await device!.delete();
      device = null;
    }
    await messaging.deleteToken();
  }
  // DISPOSE SECTION

  //Stop Listening
  Future<void> dispose() async
  {
    await tokenSubscription?.cancel();
    await notificationSubscription?.cancel();

    tokenSubscription = null;
    notificationSubscription = null;
  }
}