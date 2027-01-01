// Member 4 (Task 4) | Screens 2, 7, 9, 15–16, 19 | Widgets pp. 12–13, 18, 20, 26–27, 30 | Firebase pp. 5, 11 | Request permission, store device tokens and listen for updates. | Shared with Yousef, Joanne, Member 3

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

// _______________ IMPORTS _______________

class NotificationService
{
  // SINGLETON SECTION

  static final NotificationService _instance =
      NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  // كل الصفحات بتستخدم نفس السيرفس، بس كل تسجيل دخول إله جلسة خاصة

  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseMessaging messaging = FirebaseMessaging.instance;

  StreamSubscription<String>? tokenSubscription;
  StreamSubscription<RemoteMessage>? notificationSubscription;

  //Kept for compatibility with AuthService.signOut()
  DocumentReference<Map<String, dynamic>>? device;

  void Function(RemoteMessage message)? _onReceived;
  String? _callbackUid;
  String? _owner;
  bool _ready = false;
  int _session = 0;
  int _tokenVersion = 0;

  //A sign-out timeout does not cancel an FCM operation.
  Future<void>? _reset;

  bool get _supported => !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  String get currentUserId
  {
    final user = auth.currentUser;
    if(user == null) throw StateError('No user is signed in');
    return user.uid;
  }

  DocumentReference<Map<String, dynamic>> _profile(String uid)
  {
    return firestore.collection('users').doc(uid);
  }

  CollectionReference<Map<String, dynamic>> get devices
  {
    return _profile(currentUserId).collection('devices');
  }

  // إذا المستخدم طلع من الحساب، ما بنكمل عملية قديمة على حساب جديد
  bool _current(String uid, int session)
  {
    return _session == session &&
        _owner == uid &&
        auth.currentUser?.uid == uid;
  }

  // SETTINGS AND PERMISSIONS

  Future<bool> notificationsEnabled() async
  {
    final uid = auth.currentUser?.uid;
    if(uid == null) return false;

    final data = (await _profile(uid).get()).data();
    return auth.currentUser?.uid == uid &&
        data != null &&
        data['active'] == true &&
        data['notificationsOn'] != false;
  }

  Future<bool> requestPermission() async
  {
    if(!_supported) return false;

    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  Future<String?> getToken() => messaging.getToken();

  // DEVICE REGISTRATION

  Future<bool> _saveToken(String uid, int session, String token) async
  {
    if(!_current(uid, session) || token.trim().isEmpty) return false;

    final version = ++_tokenVersion;
    final collection = _profile(uid).collection('devices');
    var reference = device;

    if(reference == null || reference.parent.path != collection.path)
    {
      final result = await collection
          .where('token', isEqualTo: token)
          .limit(1)
          .get();

      if(!_current(uid, session) || version != _tokenVersion) return false;

      reference = result.docs.isEmpty
          ? collection.doc()
          : result.docs.first.reference;
    }

    //Keep the exact reference so logout can remove even a pending write.
    device = reference;
    await reference.set(
    {
      'token': token,
      'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return _current(uid, session) && version == _tokenVersion;
  }

  Future<void> saveToken(String token) async
  {
    final uid = _owner;
    if(uid != null && _ready) await _saveToken(uid, _session, token);
  }

  void listenToTokenChanges()
  {
    final uid = _owner;
    final session = _session;
    if(uid == null || !_ready || tokenSubscription != null) return;

    tokenSubscription = messaging.onTokenRefresh.listen((token) async
    {
      try
      {
        await _saveToken(uid, session, token);
      }
      catch(error)
      {
        debugPrint('Unable to update device token');
      }
    }, onError: (Object error)
    {
      debugPrint('Unable to listen for token changes');
    });
  }

  // FOREGROUND NOTIFICATIONS

  // بنحفظ طريقة عرض الرسالة حتى لو الإشعارات مسكّرة وقت تسجيل الدخول
  void listenToNotifications(void Function(RemoteMessage message) onReceived)
  {
    final uid = auth.currentUser?.uid;
    if(uid == null) return;

    _callbackUid = uid;
    _onReceived = onReceived;
    _startForegroundListener();
  }

  void _startForegroundListener()
  {
    final uid = _owner;
    final session = _session;
    if(uid == null || !_ready || _callbackUid != uid || _onReceived == null || notificationSubscription != null) return;

    notificationSubscription = FirebaseMessaging.onMessage.listen((message)
    {
      if(_ready && _current(uid, session) && _callbackUid == uid)
      {
        _onReceived?.call(message);
      }
    });
  }

  // INITIALIZATION SECTION

  Future<bool> initialize() => _register(enable: false);

  Future<bool> enableNotifications() => _register(enable: true);

  Future<bool> _register({required bool enable}) async
  {
    final uid = auth.currentUser?.uid;
    if(uid == null || !_supported) return false;

    final session = ++_session;
    _ready = false;
    if(_owner != uid) device = null;
    _owner = uid;

    try
    {
      await _cancelListeners();
      if(!_current(uid, session)) return false;

      //Wait for the old device token to be retired before requesting a new one.
      final pending = _reset;
      if(pending != null) await pending.timeout(const Duration(seconds: 10));
      if(!_current(uid, session)) return false;

      final user = _profile(uid);
      final data = (await user.get()).data();
      if(!_current(uid, session) || data == null || data['active'] != true)
      {
        return false;
      }

      if(!enable && data['notificationsOn'] == false) return false;

      final allowed = await requestPermission();
      if(!allowed || !_current(uid, session)) return false;

      //On iOS the Apple token may arrive after the permission dialog.
      if(defaultTargetPlatform == TargetPlatform.iOS)
      {
        for(int attempt = 0; attempt < 8; attempt++)
        {
          if(!_current(uid, session)) return false;
          if(await messaging.getAPNSToken() != null) break;
          if(attempt == 7) return false;
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }

      if(!_current(uid, session)) return false;
      final token = await getToken();
      if(token == null || !_current(uid, session)) return false;
      if(!await _saveToken(uid, session, token)) return false;
      if(!_current(uid, session)) return false;

      if(enable)
      {
        await user.update({'notificationsOn': true});
        if(!_current(uid, session)) return false;
      }

      _ready = true;
      listenToTokenChanges();
      _startForegroundListener();
      return true;
    }
    catch(error)
    {
      if(_current(uid, session))
      {
        _ready = false;
        await _cancelListeners();
      }
      debugPrint('Unable to initialize notifications');
      return false;
    }
  }

  // DISABLE AND SIGN OUT

  Future<void> disableNotifications() async
  {
    final uid = currentUserId;
    final user = _profile(uid);
    final session = ++_session;
    _ready = false;
    final previous = device;
    final cancelled = _cancelListeners();

    // نفس الحساب ممكن يكون مفتوح على أكثر من جهاز
    // بنوقف الإشعارات للحساب وبنحذف تسجيل هاد الجهاز بس
    final batch = firestore.batch();
    batch.update(user, {'notificationsOn': false});
    if(previous != null && previous.parent.path == user.collection('devices').path)
    {
      batch.delete(previous);
    }

    try
    {
      await Future.wait<void>([cancelled, batch.commit()]);
      if(session == _session && auth.currentUser?.uid == uid) device = null;
    }
    catch(error)
    {
      if(session == _session && auth.currentUser?.uid == uid)
      {
        unawaited(initialize());
      }
      rethrow;
    }
  }

  //Logout clears the callback. Disabling notifications keeps it for re-enabling.
  Future<void> removeToken() async
  {
    final previous = device;
    final uid = auth.currentUser?.uid;
    final cancelled = dispose();

    //Start both operations before waiting. Never look up a new user's device
    // after a slow Firestore delete.
    final tasks = <Future<void>>[cancelled];
    if(uid != null && previous != null &&
        previous.parent.path == _profile(uid).collection('devices').path)
    {
      tasks.add(previous.delete());
    }

    if(_supported && uid != null)
    {
      final reset = _reset ??= messaging.deleteToken();
      tasks.add(reset.whenComplete(()
      {
        if(identical(_reset, reset)) _reset = null;
      }));
    }
    await Future.wait<void>(tasks);
  }

  Future<void> _cancelListeners() async
  {
    final tokens = tokenSubscription;
    final messages = notificationSubscription;
    tokenSubscription = null;
    notificationSubscription = null;
    await Future.wait<void>([
      if(tokens != null) tokens.cancel(),
      if(messages != null) messages.cancel(),
    ]);
  }

  Future<void> dispose()
  {
    _session++;
    _ready = false;
    _owner = null;
    device = null;
    _callbackUid = null;
    _onReceived = null;
    return _cancelListeners();
  }
}
