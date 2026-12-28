// Yousef (Task 1) | Screens 2, 4, 7, 9, 11, 14–17 | Widgets pp. 12–13, 15, 18, 20, 22, 25–28 (address p. 34) | Firebase pp. 4, 6 | Saved addresses and location details copied into requests. | Shared with Joanne, Member 3, Member 4
import 'package:cloud_firestore/cloud_firestore.dart';

class Address
{
  //Address Information
  final String id;
  final String label;
  final String house;
  final String street;
  final String area;

  //Location Coordinates
  final GeoPoint? geo;

  //Constructor
  Address
  ({
    required this.id,
    required this.label,
    required this.house,
    required this.street,
    required this.area,
    this.geo,
  });

  //Convert Firestore Data to Address
  factory Address.fromMap(
    String id,
    Map<String, dynamic> data,
  )
  {
    return Address
    (
      id: id,
      label: data['label'] ?? '',
      house: data['house'] ?? '',
      street: data['street'] ?? '',
      area: data['area'] ?? '',
      geo: data['geo'] as GeoPoint?,
    );
  }

  //Convert Address to Firestore Data
  Map<String, dynamic> toMap()
  {
    return
    {
      'label': label,
      'house': house,
      'street': street,
      'area': area,
      if(geo != null)
        'geo': geo,
    };
  }

  //Address Information for Booking
  Map<String, dynamic> toRequestMap()
  {
    return toMap();
  }

  //Full Address
  String get fullAddress
  {
    return '$house, $street, $area';
  }
}