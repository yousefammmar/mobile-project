// Joanne (Task 2) | Screens 2, 4–6, 8–12, 14–18 | Widgets pp. 12–13, 15–17, 19–23, 25–29 (requests p. 36) | Firebase p. 6 | Booking details, snapshots, assignment and timestamps. | Shared with Member 3, Member 4
import 'package:cloud_firestore/cloud_firestore.dart';
import 'address.dart';
import 'request_status.dart';
import 'vehicle.dart';

class ServiceRequest {
  //Request Info
  final String id;
  //given by a cloud function just after creating request
  final int? number;
  final RequestStatus status;

  //Service Info
  final String serviceId;
  final String serviceName;
  final String serviceIcon;

  //Customer Info
  final String customerId;
  final String customerName;
  final String contactPhone;

  //Vehicle Info
  final Vehicle vehicle;

  //Address Info
  final Address address;

  //Appointment Info
  final Timestamp preferredAt;
  final String preferredDay;

  //Mechanic Info
  final String? mechanicId;
  final String? mechanicName;
  final String? mechanicPhone;

  //Timestamps
  final Timestamp? createdAt;
  final Timestamp? assignedAt;
  final Timestamp? startedAt;
  final Timestamp? completedAt;

  ServiceRequest({
    required this.id,
    this.number,
    required this.status,
    required this.serviceId,
    required this.serviceName,
    required this.serviceIcon,
    required this.customerId,
    required this.customerName,
    required this.contactPhone,
    required this.vehicle,
    required this.address,
    required this.preferredAt,
    required this.preferredDay,
    this.mechanicId,
    this.mechanicName,
    this.mechanicPhone,
    this.createdAt,
    this.assignedAt,
    this.startedAt,
    this.completedAt,
  });

  //Convert Firestore data to ServiceRequest object
  //id is document ID and data is the fields inside the document
  factory ServiceRequest.fromMap(String id, Map<String, dynamic> data) {
    return ServiceRequest(
      id: id,
      number: data['number'] as int?,
      status: RequestStatus.getValue(data['status']),
      serviceId: data['serviceId'],
      serviceName: data['serviceName'],
      serviceIcon: data['serviceIcon'],
      customerId: data['customerId'],
      customerName: data['customerName'],
      contactPhone: data['contactPhone'],
      vehicle: Vehicle.fromMap('', Map<String, dynamic>.from(data['vehicle'])),
      address: Address.fromMap('', Map<String, dynamic>.from(data['address'])),
      preferredAt: data['preferredAt'] as Timestamp,
      preferredDay: data['preferredDay'],
      mechanicId: data['mechanicId'],
      mechanicName: data['mechanicName'],
      mechanicPhone: data['mechanicPhone'],
      createdAt: data['createdAt'] as Timestamp?,
      assignedAt: data['assignedAt'] as Timestamp?,
      startedAt: data['startedAt'] as Timestamp?,
      completedAt: data['completedAt'] as Timestamp?,
    );
  }

  //Convert ServiceRequest object to Firestore data
  Map<String, dynamic> toMap() {
    return {
      'number': number,
      'status': status.value,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'serviceIcon': serviceIcon,
      'customerId': customerId,
      'customerName': customerName,
      'contactPhone': contactPhone,
      'vehicle': vehicle.toRequestMap(),
      'address': address.toRequestMap(),
      'preferredAt': preferredAt,
      'preferredDay': preferredDay,
      'mechanicId': mechanicId,
      'mechanicName': mechanicName,
      'mechanicPhone': mechanicPhone,
      'createdAt': createdAt,
      'assignedAt': assignedAt,
      'startedAt': startedAt,
      'completedAt': completedAt,
    };
  }

   // OVERDUE SECTION

  //Check if Request is Overdue
  bool get isOverdue
  {
    //Already Overdue
    if(status == RequestStatus.overdue)
    {
      return true;
    }

    //Check Request Status
    if(status != RequestStatus.newRequest &&
        status != RequestStatus.assigned)
    {
      return false;
    }

    //Check if Service Already Started
    if(startedAt != null || completedAt != null)
    {
      return false;
    }

    //Get Current Date
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    //Get Appointment Date
    final appointment = preferredAt.toDate();

    final appointmentDay = DateTime(
      appointment.year,
      appointment.month,
      appointment.day,
    );

    //Check if Appointment Date Has Passed
    return appointmentDay.isBefore(today);
  }


  //Get Actual Request Status
  RequestStatus get effectiveStatus
  {
    if(isOverdue)
    {
      return RequestStatus.overdue;
    }

    return status;
  }


  // هون بنتأكد اذا موعد الطلب مر
  // والميكانيكي لسا ما بلش بالخدمة

  // اذا مر يوم الموعد بنعتبر الطلب overdue
  // وبصير لازم العميل يعمل طلب جديد

  // اما اذا الميكانيكي بلش بالخدمة
  // بنخليه يكملها حتى لو تغير اليوم
}