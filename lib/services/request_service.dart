// Joanne (Task 2) & Yousef (Task 2A) | Screens 2, 4–6, 8–12, 14–18 | Widgets pp. 12–13, 15–17, 19–23, 25–29 | Firebase pp. 6–7, 10 | Create and track requests, assign mechanics, start and complete jobs. | Shared with Salman, Jebreel

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/request_status.dart';
import '../models/service_request.dart';
import '../models/app_user.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/validators.dart';
import '../models/user_role.dart';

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

  // CREATE REQUEST SECTION

  //Create New Customer Request
  Future<String> createRequest(ServiceRequest draft) async
  {
    //Get Current Customer ID
    final uid = currentUserId;

    //Check Service ID
    if(draft.serviceId.trim().isEmpty)
    {
      throw StateError('Please select a service');
    }

    //Check Vehicle Information
    if(draft.vehicle.make.trim().isEmpty ||
        draft.vehicle.model.trim().isEmpty ||
        draft.vehicle.plate.trim().isEmpty ||
        draft.vehicle.year <= 0)
    {
      throw StateError('Please select a valid vehicle');
    }

    //Check Address Information
    if(draft.address.area.trim().isEmpty ||
        draft.address.street.trim().isEmpty)
    {
      throw StateError('Please select a valid address');
    }

    //Validate Phone Number
    final phoneError = Validators.phone(
      draft.contactPhone,
    );

    if(phoneError != null)
    {
      throw StateError(phoneError);
    }

    //Get Appointment Information
    final appointment = draft.preferredAt.toDate();

    //Format Appointment Date
    final preferredDay =
        DateFormatter.databaseDate(appointment);

    //Customer Reference
    final customerReference = firestore
        .collection('users')
        .doc(uid);

    //Service Reference
    final serviceReference = firestore
        .collection('services')
        .doc(draft.serviceId);

    //Create Request Reference
    final reference = requests.doc();

    //Start Transaction
    await firestore.runTransaction((transaction) async
    {
      //Get Customer Information
      final customerDocument =
          await transaction.get(customerReference);

      final customerData = customerDocument.data();

      //Check Customer Account
      if(customerData == null ||
          customerData['active'] != true ||
          customerData['role'] != 'customer')
      {
        throw StateError(
          'Unable to create a request',
        );
      }

      //Get Customer Object
      final customer = AppUser.fromMap(
        customerDocument.id,
        customerData,
      );

      //Get Service Information
      final serviceDocument =
          await transaction.get(serviceReference);

      final serviceData = serviceDocument.data();

      //Check Service Availability
      if(serviceData == null ||
          serviceData['enabled'] != true)
      {
        throw StateError(
          'This service is no longer available',
        );
      }

      //Check Appointment Date and Time
      if(!appointment.isAfter(DateTime.now()))
      {
        throw StateError(
          'Please select a future appointment',
        );
      }

      //Create New Request
      transaction.set(reference,
      {
        //Request Information
        'number': null,
        'status': RequestStatus.newRequest.value,

        //Service Information
        'serviceId': serviceDocument.id,
        'serviceName': serviceData['name'],
        'serviceIcon': serviceData['icon'],

        //Customer Information
        'customerId': uid,
        'customerName': customer.fullName,
        'contactPhone': draft.contactPhone.trim(),

        //Vehicle Information
        'vehicle': draft.vehicle.toRequestMap(),

        //Address Information
        'address': draft.address.toRequestMap(),

        //Appointment Information
        'preferredAt': draft.preferredAt,
        'preferredDay': preferredDay,

        //Mechanic Information
        'mechanicId': null,
        'mechanicName': null,
        'mechanicPhone': null,

        //Timestamps
        'createdAt': FieldValue.serverTimestamp(),
        'assignedAt': null,
        'startedAt': null,
        'completedAt': null,
      });
    });

    //Return Request ID
    return reference.id;
  }


  // هون بنجيب معلومات الكستمر من الفايربيس
  // وبنتأكد انه حسابه فعال وانه فعلا كستمر

  // وبنتأكد انه الخدمة اللي اختارها
  // لسا متاحة وما سكرها المانجر

  // وبنتأكد انه الموعد اللي اختاره
  // ما مر وقته

  // وبنخزن نسخة من معلومات السيارة والعنوان
  // عشان لو الكستمر عدلهم بعدين
  // ما تتغير معلومات الطلب القديم

  // وبنخلي معلومات الميكانيكي فاضية
  // لحد ما المانجر يعين ميكانيكي على الطلب

  // وبالاخر بنرجع ال ID الخاص بالطلب
  // عشان نستخدمه بصفحة Request Sent

  // CUSTOMER REQUESTS SECTION

  //Watch Current Customer Requests
  Stream<List<ServiceRequest>> watchMyRequests()
  {
    return requests
        .where('customerId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot)
    {
      //Convert Documents to Service Requests
      final customerRequests = snapshot.docs.map((document)
      {
        return ServiceRequest.fromMap(
          document.id,
          document.data(),
        );
      }).toList();

      //Sort Requests From Newest to Oldest
      customerRequests.sort((a, b)
      {
        final first =
            a.createdAt?.millisecondsSinceEpoch ?? 0;

        final second =
            b.createdAt?.millisecondsSinceEpoch ?? 0;

        return second.compareTo(first);
      });

      return customerRequests;
    });
  }


  // هون بنجيب كل الطلبات الخاصة بالكستمر
  // سواء كانت جديدة او مكتملة او منتهي موعدها

  // وبعدين بصفحة الطلبات بنفصلهم
  // باستخدام effectiveStatus
  // الى Active و Past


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

  // MECHANIC WORKLOAD SECTION

  //Watch Mechanic Workload for Selected Day
  Stream<Map<String, int>> watchWorkload(
    String preferredDay,
  )
  {
    return requests
        .where(
          'preferredDay',
          isEqualTo: preferredDay,
        )
        .snapshots()
        .map((snapshot)
    {
      //Create Workload Map
      final workload = <String, int>{};

      //Loop Through Requests
      for(final document in snapshot.docs)
      {
        //Get Request Information
        final request = ServiceRequest.fromMap(
          document.id,
          document.data(),
        );

        //Get Mechanic ID
        final mechanicId = request.mechanicId;

        //Check Mechanic Assignment
        if(mechanicId == null ||
            mechanicId.trim().isEmpty)
        {
          continue;
        }

        //Get Actual Request Status
        final status = request.effectiveStatus;

        //Check Active Jobs
        if(status != RequestStatus.assigned &&
            status != RequestStatus.inProgress)
        {
          continue;
        }

        //Get Current Job Count
        final currentJobs =
            workload[mechanicId] ?? 0;

        //Increase Mechanic Workload
        workload[mechanicId] = currentJobs + 1;
      }

      //Return Mechanic Workload
      return workload;
    });
  }


  // هون بنجيب كل الطلبات الموجودة
  // بنفس اليوم اللي اختاره الكستمر

  // وبنمر على كل طلب وبنشوف
  // مين الميكانيكي المسؤول عنه

  // وبنحسب كم شغلة عند كل ميكانيكي
  // وبنخزن العدد داخل Map

  // ال Key هو ال ID الخاص بالميكانيكي
  // وال Value هو عدد الشغلات اللي عنده

  // وما بنحسب الطلبات المكتملة
  // او الطلبات اللي انتهى موعدها

  // عشان المانجر يعرف مين عليه ضغط اقل
  // قبل ما يعين ميكانيكي على طلب جديد

  // ASSIGN MECHANIC SECTION

  //Assign Mechanic to Request
  Future<void> assignMechanic(
    String requestId,
    AppUser mechanic,
  ) async
  {
    //Request Reference
    final reference = requests.doc(requestId);

    //Manager Reference
    final managerReference = firestore
        .collection('users')
        .doc(currentUserId);

    //Mechanic Reference
    final mechanicReference = firestore
        .collection('users')
        .doc(mechanic.uid);

    //Start Transaction
    await firestore.runTransaction((transaction) async
    {
      //Get Manager Information
      final managerDocument =
          await transaction.get(managerReference);

      final managerData = managerDocument.data();

      //Check Manager Account
      if(managerData == null ||
          managerData['active'] != true ||
          managerData['role'] != 'manager')
      {
        throw StateError(
          'You cannot assign mechanics',
        );
      }

      //Get Request Information
      final document =
          await transaction.get(reference);

      final data = document.data();

      //Check Request
      if(data == null)
      {
        throw StateError('Request not found');
      }

      //Convert Document to Service Request
      final request = ServiceRequest.fromMap(
        document.id,
        data,
      );

      //Check Overdue Request
      if(request.isOverdue)
      {
        throw StateError(
          'Cannot assign an overdue request',
        );
      }

      //Check Request Status
      if(request.status != RequestStatus.newRequest ||
          request.mechanicId != null ||
          request.startedAt != null ||
          request.completedAt != null)
      {
        throw StateError(
          'This request cannot be assigned',
        );
      }

      //Get Mechanic Information
      final mechanicDocument =
          await transaction.get(mechanicReference);

      final mechanicData = mechanicDocument.data();

      //Check Mechanic Account
      if(mechanicData == null ||
          mechanicData['active'] != true)
      {
        throw StateError(
          'Mechanic unavailable',
        );
      }

      //Convert Document to AppUser
      final selectedMechanic = AppUser.fromMap(
        mechanicDocument.id,
        mechanicData,
      );

      //Check Mechanic Role
      if(selectedMechanic.role != UserRole.mechanic)
      {
        throw StateError(
          'Invalid mechanic account',
        );
      }

      //Check Mechanic Availability
      if(selectedMechanic.offUntil != null)
      {
        //Get Mechanic Return Date
        final back = DateTime.tryParse(
          selectedMechanic.offUntil!,
        );

        //Check Return Date
        if(back == null)
        {
          throw StateError(
            'Invalid mechanic return date',
          );
        }

        //Get Appointment Date
        final appointment =
            request.preferredAt.toDate();

        final appointmentDay = DateTime(
          appointment.year,
          appointment.month,
          appointment.day,
        );

        //Get Return Day
        final returnDay = DateTime(
          back.year,
          back.month,
          back.day,
        );

        //Check Availability
        if(appointmentDay.isBefore(returnDay))
        {
          throw StateError(
            'Mechanic unavailable on this date',
          );
        }
      }

      //Assign Mechanic
      transaction.update(reference,
      {
        'status': RequestStatus.assigned.value,
        'mechanicId': selectedMechanic.uid,
        'mechanicName': selectedMechanic.fullName,
        'mechanicPhone': selectedMechanic.phone,
        'assignedAt': FieldValue.serverTimestamp(),
      });
    });
  }


  // هون بنتأكد انه الشخص اللي بده يعين الميكانيكي
  // هو مانجر وحسابه فعال

  // وبنتأكد انه الطلب لسا جديد
  // وما مر موعده وما تعين عليه ميكانيكي

  // وبنتأكد انه الميكانيكي حسابه فعال
  // وانه متوفر بيوم الموعد

  // استخدمنا Transaction عشان لو اثنين مانجر
  // حاولوا يعينوا ميكانيكي لنفس الطلب
  // ما يصير تعارض بينهم


  // MECHANIC JOBS SECTION

  //Watch Today's Mechanic Jobs
  Stream<List<ServiceRequest>> watchMechanicJobs()
  {
    return requests
        .where('mechanicId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot)
    {
      //Get Current Date
      final day = today;

      //Convert Documents to Service Requests
      final jobs = snapshot.docs.map((document)
      {
        return ServiceRequest.fromMap(
          document.id,
          document.data(),
        );
      }).where((job)
      {
        //Get Actual Request Status
        final status = job.effectiveStatus;

        //Keep Unfinished Jobs
        if(status == RequestStatus.inProgress)
        {
          return true;
        }

        //Show Today's Assigned Jobs Only
        return status == RequestStatus.assigned &&
            job.preferredDay == day;
      }).toList();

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

  // اما الطلبات اللي انتهى موعدها وما بلش فيها
  // ما رح تظهر مع طلبات اليوم


  // HISTORY SECTION

  //Watch Completed and Overdue Mechanic Jobs
  Stream<List<ServiceRequest>> watchMechanicHistory()
  {
    return requests
        .where('mechanicId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot)
    {
      //Convert Documents to Service Requests
      final jobs = snapshot.docs.map((document)
      {
        return ServiceRequest.fromMap(
          document.id,
          document.data(),
        );
      }).where((job)
      {
        //Get Actual Request Status
        final status = job.effectiveStatus;

        //Show Completed and Overdue Jobs
        return status == RequestStatus.completed ||
            status == RequestStatus.overdue;
      }).toList();

      //Sort Jobs From Newest to Oldest
      jobs.sort((a, b)
      {
        final first =
            a.completedAt ?? a.preferredAt;

        final second =
            b.completedAt ?? b.preferredAt;

        return second.compareTo(first);
      });

      return jobs;
    });
  }


  // هون بنجيب الطلبات اللي خلصها الميكانيكي
  // والطلبات اللي مر موعدها وما بلش فيها

  // الطلب المكتمل بنرتبه حسب وقت الانتهاء
  // والطلب المنتهي موعده بنرتبه حسب وقت الموعد


  // REQUEST DETAILS SECTION

  //Watch Single Request
  Stream<ServiceRequest?> watchRequest(String requestId)
  {
    return requests
        .doc(requestId)
        .snapshots()
        .map((document)
    {
      //Get Request Information
      final data = document.data();

      //Check Request
      if(data == null)
      {
        return null;
      }

      //Convert Document to Service Request
      return ServiceRequest.fromMap(
        document.id,
        data,
      );
    });
  }


  // هون بنجيب طلب واحد باستخدام ال ID تاعه
  // وبنراقب اي تغيير بصير عليه بالفايربيس
  // عشان تتحدث تفاصيل الطلب مباشرة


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
        throw StateError(
          'This job is not assigned to you',
        );
      }

      //Convert Document to Service Request
      final request = ServiceRequest.fromMap(
        document.id,
        data,
      );

      //Check Overdue Request
      if(request.isOverdue)
      {
        throw StateError(
          'This appointment is overdue',
        );
      }

      //Check Appointment Date
      if(request.preferredDay != today)
      {
        throw StateError(
          'You can only start this job on its appointment day',
        );
      }

      //Check Request Status
      if(request.status != RequestStatus.assigned ||
          request.startedAt != null ||
          request.completedAt != null)
      {
        throw StateError(
          'This job cannot be started',
        );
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

  // وبنتأكد انه موعد الطلب هو اليوم
  // وانه الطلب مش منتهي موعده

  // عشان الميكانيكي ما يقدر يبلش شغل
  // قبل يوم الموعد او بعد ما يمر يوم الموعد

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
        throw StateError(
          'This job is not assigned to you',
        );
      }

      //Check Request Status
      if(data['status'] != RequestStatus.inProgress.value ||
          data['startedAt'] == null ||
          data['completedAt'] != null)
      {
        throw StateError(
          'This job is not in progress',
        );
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

  // ما بنفحص تاريخ الموعد هون
  // عشان لو الميكانيكي بلش شغل اليوم
  // وما خلصه بقدر يكمله باليوم الثاني
}