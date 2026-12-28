// Yousef (Task 1) | Screens 2, 4, 6–11, 14–18 | Widgets pp. 12–13, 15, 17–22, 25–29 (vehicle p. 34) | Firebase pp. 4, 6 | Saved vehicles and vehicle details copied into requests. | Shared with Joanne, Member 3, Member 4
import 'package:cloud_firestore/cloud_firestore.dart';

class Vehicle
{
  //Vehicle Information
  final String id;
  final String make;
  final String model;
  final int year;
  final String plate;

  //Timestamp
  final Timestamp? createdAt;

  //Constructor
  Vehicle
  ({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.plate,
    this.createdAt,
  });

  //Convert Firestore Data to Vehicle
  factory Vehicle.fromMap(
    String id,
    Map<String, dynamic> data,
  )
  {
    return Vehicle
    (
      id: id,
      make: data['make'] ?? '',
      model: data['model'] ?? '',
      year: (data['year'] as num?)?.toInt() ?? 0,
      plate: data['plate'] ?? '',
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  //Convert Vehicle to Firestore Data
  Map<String, dynamic> toMap()
  {
    return
    {
      'make': make,
      'model': model,
      'year': year,
      'plate': plate,
      if(createdAt != null)
        'createdAt': createdAt,
    };
  }

  //Vehicle Information for Booking Requests
  Map<String, dynamic> toRequestMap()
  {
    return
    {
      'make': make,
      'model': model,
      'year': year,
      'plate': plate,
    };
  }

  //Vehicle Display Name
  String get displayName
  {
    return '$make $model $year';
  }
}