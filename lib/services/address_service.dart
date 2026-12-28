// Yousef (Task 1) | Screens 2, 7 | Widgets pp. 12–13, 18 | Firebase pp. 4, 10 | List and add addresses for profile and booking. | Shared with Joanne

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/address.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/address.dart';

class AddressService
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

  //Addresses Collection
  CollectionReference<Map<String, dynamic>> get addresses
  {
    return firestore
        .collection('users')
        .doc(currentUserId)
        .collection('addresses');
  }

  //Get All Addresses
  Future<List<Address>> getAddresses() async
  {
    final snapshot = await addresses
        .orderBy('label')
        .get();

    return snapshot.docs.map((document)
    {
      return Address.fromMap(
        document.id,
        document.data(),
      );
    }).toList();
  }

  //Watch Addresses in Real Time
  Stream<List<Address>> watchAddresses()
  {
    return addresses
        .orderBy('label')
        .snapshots()
        .map((snapshot)
        {
          return snapshot.docs.map((document)
          {
            return Address.fromMap(
              document.id,
              document.data(),
            );
          }).toList();
        });
  }

  //Add New Address
  Future<String> addAddress(Address address) async
  {
    final document = await addresses.add(
      address.toMap(),
    );

    return document.id;
  }

  //Get Single Address
  Future<Address?> getAddress(String addressId) async
  {
    final document = await addresses.doc(addressId).get();

    if(!document.exists)
    {
      return null;
    }

    return Address.fromMap(
      document.id,
      document.data()!,
    );
  }
}