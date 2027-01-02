// Joanne (Task 2) | Screens 2, 4–6, 8–12, 14–18 | Widgets pp. 12–13, 15–17, 19–23, 25–29 | Firebase pp. 6–7, 10 | Create and track requests, assign mechanics, start and complete jobs. | Shared with Member 3, Member 4

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/request_status.dart';
import '../models/service_request.dart';

//_________________________IMPORTS_________________________

class RequestService
{
  //Firebase
  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth auth =
      FirebaseAuth.instance;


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


  //Requests Collection
  CollectionReference<Map<String, dynamic>> get requests
  {
    return firestore.collection('requests');
  }


  // DATE SECTION

  //Get Current Date
  String get today
  {
    final date = DateTime.now();

    final year = date.year;

    final month =
        date.month.toString().padLeft(2, '0');

    final day =
        date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }


  // هون بنحول التاريخ لنفس الصيغة
  // الموجودة داخل الفايربيس
  // YYYY-MM-DD

  // MANAGER REQUESTS SECTION

  //Watch All Requests
  Stream<List<ServiceRequest>> watchRequests()
  {
    return requests
        .snapshots()
        .map((snapshot)
    {
      //Convert Documents to Service Requests
      final allRequests = snapshot.docs.map((document)
      {
        return ServiceRequest.fromMap(
          document.id,
          document.data(),
        );
      }).toList();

      //Sort Requests From Newest to Oldest
      allRequests.sort((a, b)
      {
        final first =
            a.createdAt?.millisecondsSinceEpoch ?? 0;

        final second =
            b.createdAt?.millisecondsSinceEpoch ?? 0;

        return second.compareTo(first);
      });

      return allRequests;
    });
  }


  // هون بنجيب كل الطلبات الموجودة بالفايربيس
  // وبنحول كل document لاوبجكت من ServiceRequest
  // وبنرتب الطلبات من الاجدد للاقدم

  // استخدمنا Stream عشان اي طلب جديد
  // يظهر عند المانجر مباشرة بدون ما يعمل refresh

  // MECHANIC JOBS SECTION

  //Watch All Mechanic Jobs
  Stream<List<ServiceRequest>> watchMechanicJobs()
  {
    return requests
        .where('mechanicId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot)
    {
      //Convert Documents to Service Requests and filter active jobs in memory
      final jobs = snapshot.docs
          .map((document) => ServiceRequest.fromMap(document.id, document.data()))
          .where((job) =>
              job.status == RequestStatus.assigned ||
              job.status == RequestStatus.inProgress)
          .toList();

      //Sort Jobs
      jobs.sort((a, b)
      {
        //Prioritize Active Jobs
        if(a.status != b.status)
        {
          return a.status == RequestStatus.inProgress
              ? -1
              : 1;
        }

        //Sort by Appointment Time
        return a.preferredAt.compareTo(b.preferredAt);
      });

      return jobs;
    });
  }


// هون بنجيب الطلبات الخاصة بالميكانيكي
// وبنعرض مواعيد اليوم والشغل اللي لسا ما خلصه
// حتى لو بلش فيه باليوم اللي قبله

// وبنعطي الاولوية للشغل اللي بلش فيه
// وبعدها بنرتب باقي المواعيد حسب الوقت


  // HISTORY SECTION

  //Watch Completed Mechanic Jobs
  Stream<List<ServiceRequest>> watchMechanicHistory()
  {
    return requests
        .where('mechanicId', isEqualTo: currentUserId)
        .where(
          'status',
          isEqualTo: RequestStatus.completed.value,
        )
        .snapshots()
        .map((snapshot)
    {
      final jobs = snapshot.docs.map((document)
      {
        return ServiceRequest.fromMap(
          document.id,
          document.data(),
        );
      }).toList();

      //Sort Completed Jobs From Newest to Oldest
      jobs.sort((a, b)
      {
        final first = a.completedAt?.millisecondsSinceEpoch ?? 0;
        final second = b.completedAt?.millisecondsSinceEpoch ?? 0;

        return second.compareTo(first);
      });

      return jobs;
    });
  }


  // هون بنجيب كل الطلبات اللي خلصها الميكانيكي
  // وبنعرض اخر طلب خلصه بالاول


  // REQUEST DETAILS SECTION

  //Watch Single Request
  Stream<ServiceRequest?> watchRequest(String requestId)
  {
    return requests
        .doc(requestId)
        .snapshots()
        .map((document)
    {
      final data = document.data();

      if(data == null)
      {
        return null;
      }

      return ServiceRequest.fromMap(
        document.id,
        data,
      );
    });
  }


  // START SERVICE SECTION

  //Start Assigned Job
  Future<void> startService(String requestId) async
  {
    final reference = requests.doc(requestId);

    final uid = currentUserId;

    await firestore.runTransaction((transaction) async
    {
      //Get Request Information
      final document = await transaction.get(reference);

      final data = document.data();

      //Check Request
      if(data == null)
      {
        throw StateError('Request not found');
      }

      //Check Assigned Mechanic
      if(data['mechanicId'] != uid)
      {
        throw StateError('This job is not assigned to you');
      }

      //Check Request Status
      if(data['status'] != RequestStatus.assigned.value || data['startedAt'] != null)
      {
        throw StateError('This job cannot be started');
      }

      //Update Request Status
      transaction.update(reference,
      {
        'status': RequestStatus.inProgress.value,
        'startedAt': FieldValue.serverTimestamp(),
      });
    });
  }


  // هون بنتأكد انه الطلب تابع للميكانيكي
  // وانه لسا ما بلش فيه
  // وبعدين بنسجل وقت بداية الشغل من الفايربيس


  // COMPLETE SERVICE SECTION

  //Complete Active Job
  Future<void> completeService(String requestId) async
  {
    final reference = requests.doc(requestId);

    final uid = currentUserId;

    await firestore.runTransaction((transaction) async
    {
      //Get Request Information
      final document = await transaction.get(reference);

      final data = document.data();

      //Check Request
      if(data == null)
      {
        throw StateError('Request not found');
      }

      //Check Assigned Mechanic
      if(data['mechanicId'] != uid)
      {
        throw StateError('This job is not assigned to you');
      }

      //Check Request Status
      if(data['status'] != RequestStatus.inProgress.value || data['startedAt'] == null || data['completedAt'] != null)
      {
        throw StateError('This job is not in progress');
      }

      //Complete Request
      transaction.update(reference,
      {
        'status': RequestStatus.completed.value,
        'completedAt': FieldValue.serverTimestamp(),
      });
    });
  }


  // هون بنحول حالة الطلب لمكتمل
  // وبنسجل وقت انتهاء الخدمة
  // عشان نقدر نحسب مدة الشغل بعدين
}