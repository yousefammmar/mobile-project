// Yousef (Task 1) | Screens 2, 7 | Widgets pp. 12–13, 18 | Firebase pp. 4, 10 | List and add vehicles for profile and booking. | Shared with Joanne

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/vehicle.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/vehicle.dart';

class VehicleService
{
  //Firebase
  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth auth =
      FirebaseAuth.instance;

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

  //Vehicles Collection
  CollectionReference<Map<String, dynamic>> get vehicles
  {
    return firestore
        .collection('users')
        .doc(currentUserId)
        .collection('vehicles');
  }

  //Get All Vehicles
  Future<List<Vehicle>> getVehicles() async
  {
    final snapshot = await vehicles
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((document)
    {
      return Vehicle.fromMap(
        document.id,
        document.data(),
      );
    }).toList();
  }

  //Watch Vehicles in Real Time
  Stream<List<Vehicle>> watchVehicles()
  {
    return vehicles
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot)
        {
          return snapshot.docs.map((document)
          {
            return Vehicle.fromMap(
              document.id,
              document.data(),
            );
          }).toList();
        });
  }

  //Add New Vehicle
  Future<String> addVehicle(Vehicle vehicle) async
  {
    final document = await vehicles.add(
      {
        ...vehicle.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      },
    );

    return document.id;
  }

  //Get Single Vehicle
  Future<Vehicle?> getVehicle(String vehicleId) async
  {
    final document = await vehicles.doc(vehicleId).get();

    if(!document.exists)
    {
      return null;
    }

    return Vehicle.fromMap(
      document.id,
      document.data()!,
    );
  }

  //Update Vehicle
  Future<void> updateVehicle(Vehicle vehicle) async
  {
    await vehicles.doc(vehicle.id).update(
      {
        'make': vehicle.make.trim(),
        'model': vehicle.model.trim(),
        'year': vehicle.year,
        'plate': vehicle.plate.trim(),
      },
    );
  }

  //Delete Vehicle
  Future<void> deleteVehicle(String vehicleId) async
  {
    await vehicles.doc(vehicleId).delete();
  }
}