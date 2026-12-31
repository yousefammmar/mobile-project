// Member 3 (Task 3) | Screens 1, 13 | Widgets pp. 11, 24 | Firebase pp. 5, 10 | List bookable services and manage the full catalogue. | Shared with Joanne

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/service.dart';
// _______________ IMPORTS _______________

class CatalogService 
{
  //FireBase
  final FirebaseFirestore firestore= FirebaseFirestore.instance;
  //Services Collection
  CollectionReference<Map<String, dynamic>> get services
  {
    return firestore.collection('services');
  }



  // READ SECTION



  //Get All Services
  Future<List<Service>> getServices() async
  {
    final snapshot = await services
        .orderBy('sortOrder')
        .get();

    return snapshot.docs.map((document)
    {
      return Service.fromMap(
        document.id,
        document.data(),
      );
    }).toList();
  }

  //Get Service By ID
  Future<Service?> getService(String id) async
  {
    final document = await services.doc(id).get();

    if(!document.exists)
    {
      return null;
    }

    return Service.fromMap(
      document.id,
      document.data()!,
    );
  }
  // REAL TIME SECTION
  //Watch All Services (Manager)
  Stream<List<Service>> watchServices()
  {
    return services
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot)
    {
      return snapshot.docs.map((document)
      {
        return Service.fromMap(
          document.id,
          document.data(),
        );
      }).toList();
    });
  }
//Watch Enabled Services (Customer)
  Stream<List<Service>> watchEnabledServices()
  {
    return services
        .where('enabled', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot)
    {
      return snapshot.docs.map((document)
      {
        return Service.fromMap(
          document.id,
          document.data(),
        );
      }).toList();
    });
  }
  // عشان نضل متذكرين هسا عنا احنا نوعين من الخدمات الي رح تكون موجوده 
  // اشي رح يبين واشي لا بناء على الموجودين جوا ال "watchEnabledServices" ليش؟ 
  // احنا عنا مثلا ٥٠ خدمه بس انا ما عندي ناس كفايه عشان يشتغلو كل ال٥٠ خدمه هذول 
  // فبقلل العدد لحد ٢٠ خدمه وبشتغل بناء على هاض الحكي وهدول ال٢٠ الي رح يبينو لليوزر العادي 
  

  // CREATE SECTION

  //Add New Service
  Future<String> addService(Service service) async
  {
    //Validate Service Information
    validateService(service);

    final document = await services.add(
      service.toMap(),
    );

    return document.id;
  }

  // Update Section

  //Update Service Information
  Future<void> updateService(Service service) async
  {
    //Check Service ID
    if(service.id.trim().isEmpty)
    {
      throw ArgumentError('Service ID is required');
    }

    //Validate Service Information
    validateService(service);

    await services.doc(service.id).update(
      service.toMap(),
    );
  }

  //Enable or Disable Service
  Future<void> toggleService(
    String id,
    bool enabled,
  ) async
  {
    //Check Service ID
    if(id.trim().isEmpty)
    {
      throw ArgumentError('Service ID is required');
    }

    await services.doc(id).update(
    {
      'enabled': enabled,
    });
  }




  // Validation Section

  //Validate Service Information
  void validateService(Service service)
  {
    //Service Name
    if(service.name.trim().isEmpty)
    {
      throw ArgumentError('Service name is required');
    }

    //Service Icon
    if(service.icon.trim().isEmpty)
    {
      throw ArgumentError('Service icon is required');
    }

    //Service Duration
    if(service.durationMin <= 0)
    {
      throw ArgumentError('Invalid service duration');
    }

    //Service Sort Order
    if(service.sortOrder < 0)
    {
      throw ArgumentError('Invalid service order');
    }
  }

}