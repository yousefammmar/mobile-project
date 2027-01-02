// Yousef (Task 3A) | Screen 8 | Widgets pp. 19, 37 | Firebase p. 10 | Manager dashboard, counts and new requests. | Shared with Salman

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/app_user.dart';
import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/stat_tile.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/text_link.dart';

typedef _Document = QueryDocumentSnapshot<Map<String, dynamic>>;

class DashboardScreen extends StatefulWidget
{
  //Navigation Actions
  final ValueChanged<String>? onOpenRequest;
  final ValueChanged<String>? onViewRequests;

  //Constructor
  const DashboardScreen({
    super.key,
    this.onOpenRequest,
    this.onViewRequests,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
{
  //Services
  final users = UserService();
  final auth = AuthService();

  //Profile and Request Streams
  late final profile = users.getUserStream(users.currentUserId);
  late Stream<QuerySnapshot<Map<String, dynamic>>> requests;

  //Dashboard Timer
  late final Timer clock;

  //Watch Requests in Real Time
  Stream<QuerySnapshot<Map<String, dynamic>>> watchRequests()
  {
    return FirebaseFirestore.instance.collection('requests').snapshots();
  }

  //Initialize Requests and Timer
  @override
  void initState()
  {
    super.initState();
    requests = watchRequests();

    // Refresh the greeting and daily count when no bookings change.
    clock = Timer.periodic(const Duration(minutes: 1), (_)
    {
      if(mounted) setState(() {});
    });
  }

  //Stop Timer
  @override
  void dispose()
  {
    clock.cancel();
    super.dispose();
  }

  //Manager Greeting
  String greeting(String name)
  {
    final hour = DateTime.now().hour;
    final period = hour < 12 ? 'morning' : hour < 18 ? 'afternoon' : 'evening';
    final first = name.trim().split(RegExp(r'\s+')).first;
    return first.isEmpty ? 'Good $period' : 'Good $period, $first';
  }

  //Sign Out
  Future<void> signOut() async
  {
    try
    {
      await auth.signOut();
    }
    catch(error)
    {
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to sign out. Please try again.')),
      );
    }
  }

  //View Requests
  void viewRequests(String filter, String title, List<_Document> items)
  {
    //Open the Requests Tab
    if(widget.onViewRequests != null)
    {
      widget.onViewRequests!(filter);
      return;
    }

    // Show a preview until the requests screen is connected.
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.8,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            PageHeading(title: title, trailing: const CloseButton()),
            const SizedBox(height: 16),
            if(items.isEmpty) const Text('No matching requests.'),
            for(final item in items)
              _RequestTile(
                item: item,
                onOpen: widget.onOpenRequest == null ? null : (id)
                {
                  Navigator.pop(context);
                  widget.onOpenRequest!(id);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //Manager Information
                    Row(
                      children: [
                        Expanded(child: Text('Torque Auto Care · Manager',
                          style: AppTextStyles.label.copyWith(color: Colors.black54))),
                        IconButton(
                          tooltip: 'Sign out',
                          onPressed: signOut,
                          icon: const Icon(Icons.logout, size: 21),
                        ),
                      ],
                    ),

                    //Manager Greeting
                    StreamBuilder<AppUser?>(
                      stream: profile,
                      builder: (context, snapshot)
                      {
                        return PageHeading(title: greeting(snapshot.data?.fullName ?? ''));
                      },
                    ),
                  ],
                ),
              ),
            ),

            //Load Requests
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: requests,
              builder: (context, snapshot)
              {
                //Error
                if(snapshot.hasError)
                {
                  return SliverToBoxAdapter(
                    child: Column(
                      children: [
                        const Text('Unable to load requests.'),
                        TextButton(
                          onPressed: () => setState(() => requests = watchRequests()),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }

                //Loading
                if(!snapshot.hasData)
                {
                  return const SliverToBoxAdapter(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                //Newest Requests First
                final all = snapshot.data!.docs.toList();
                all.sort((a, b)
                {
                  final first = _date(a.data()['createdAt'])?.millisecondsSinceEpoch ?? 0;
                  final second = _date(b.data()['createdAt'])?.millisecondsSinceEpoch ?? 0;
                  return second.compareTo(first);
                });

                //Get New Requests
                final fresh = all.where((document)
                {
                  //Convert Document to Service Request
                  final request = ServiceRequest.fromMap(
                    document.id,
                    document.data(),
                  );

                  //Exclude Overdue Requests
                  return request.effectiveStatus ==
                      RequestStatus.newRequest;

                }).toList();


                //Get Active Requests
                final active = all.where((document)
                {
                  return document.data()['status'] ==
                      RequestStatus.inProgress.value;

                }).toList();


                // هون بنجيب الطلبات الجديدة
                // وبنتأكد انه موعدها لسا ما انتهى

                // عشان ما ينحسب الطلب المنتهي موعده
                // مع الطلبات اللي المانجر لازم يعين عليها ميكانيكي

                // اما الطلبات اللي الميكانيكي بلش فيها
                // بتضل محسوبة حتى لو مر يوم الموعد

                // Count jobs by completion date, regardless of the booking date.
                final now = DateTime.now();
                final done = all.where((d)
                {
                  final data = d.data();
                  return data['status'] == 'completed' &&
                      DateUtils.isSameDay(_date(data['completedAt']), now);
                }).toList();

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index)
                    {
                      //Dashboard Statistics
                      if(index == 0)
                      {
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              //New Requests
                              Expanded(
                                child: StatTile(
                                  label: 'New requests',
                                  count: fresh.length,
                                  selected: true,
                                  onTap: () => viewRequests('new', 'New requests', fresh),
                                ),
                              ),
                              const SizedBox(width: 9),

                              //In Progress
                              Expanded(
                                child: StatTile(
                                  label: 'In progress',
                                  count: active.length,
                                  onTap: () => viewRequests('in_progress', 'In progress', active),
                                ),
                              ),
                              const SizedBox(width: 9),

                              //Done Today
                              Expanded(
                                child: StatTile(
                                  label: 'Done today',
                                  count: done.length,
                                  onTap: () => viewRequests('done_today', 'Done today', done),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      //New Requests Heading
                      if(index == 1)
                      {
                        return Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            children: [
                              Expanded(child: Text('New requests',
                                style: AppTextStyles.title.copyWith(fontSize: 19))),

                              //See All Requests
                              TextLink(
                                text: 'See all',
                                onPressed: () => viewRequests('all', 'Requests', all),
                              ),
                            ],
                          ),
                        );
                      }

                      //Empty List
                      if(fresh.isEmpty)
                      {
                        return const Card(child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No new requests.'),
                        ));
                      }

                      // Skip the statistics and heading rows.
                      return _RequestTile(
                        item: fresh[index - 2],
                        onOpen: widget.onOpenRequest,
                      );
                    }, childCount: fresh.isEmpty ? 3 : fresh.length + 2),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

//Convert Firebase Timestamp to Local Time
DateTime? _date(Object? value)
{
  return value is Timestamp ? value.toDate().toLocal() : null;
}

//Request Card
class _RequestTile extends StatelessWidget
{
  //Request Information
  final _Document item;
  final ValueChanged<String>? onOpen;

  //Constructor
  const _RequestTile({required this.item, this.onOpen});

  //Service Icons
  static const icons = {
    'oil': Icons.water_drop_outlined,
    'tyre': Icons.tire_repair,
    'brake': Icons.album_outlined,
    'battery': Icons.battery_charging_full,
    'wash': Icons.auto_awesome_outlined,
    'ac': Icons.ac_unit,
  };

  @override
  Widget build(BuildContext context)
  {
    //Customer and Vehicle Information
    final data = item.data();
    final vehicle = data['vehicle'];
    final car = vehicle is Map
        ? [vehicle['make'], vehicle['model']].whereType<String>().join(' ') : '';
    final customer = data['customerName']?.toString() ?? 'Customer';
    final name = data['serviceName']?.toString() ?? 'Service';
        //Convert Document to Service Request
    final request = ServiceRequest.fromMap(
      item.id,
      data,
    );

    //Get Actual Request Status
    final status = request.effectiveStatus.value;


    // هون بنستخدم الحالة الفعلية للطلب
    // عشان اذا انتهى موعده يظهر Overdue
    // حتى لو كانت حالته بالفايربيس لسا New او Assigned

    //Appointment Date
    final when = _date(data['preferredAt']);
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final date = when == null ? 'No date' :
        '${days[when.weekday - 1]} ${when.day} ${months[when.month - 1]}';

    //Full Address
    final address = data['address'];
    final location = address is Map
        ? [address['house'], address['street'], address['area']].whereType<String>().join(', ') : '';

    //Open Request Details
    void open()
    {
      //Open the Selected Request
      if(onOpen != null)
      {
        onOpen!(item.id);
        return;
      }

      //Request Preview
      showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PageHeading(title: name, trailing: const CloseButton()),
                const SizedBox(height: 12),
                InfoCard(children: [
                  // Use the document ID when a request number is unavailable.
                  InfoRow(
                    icon: Icons.receipt_long_outlined,
                    label: 'Request',
                    value: (data['number'] ?? item.id).toString(),
                    trailing: StatusChip(status: status),
                  ),
                  InfoRow(
                    icon: Icons.person_outline,
                    label: 'Customer',
                    value: customer,
                  ),
                  InfoRow(
                    icon: Icons.directions_car_outlined,
                    label: 'Vehicle',
                    value: car.isEmpty ? 'Unavailable' : car,
                  ),
                  InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Address',
                    value: location.isEmpty ? 'Unavailable' : location,
                  ),
                  InfoRow(
                    icon: Icons.schedule,
                    label: 'Preferred appointment',
                    value: when == null ? date : '$date · ${TimeOfDay.fromDateTime(when).format(context)}',
                  ),
                ]),
              ],
            ),
          ),
        ),
      );
    }

    //Request Card Design
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                //Service Icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.peach,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icons[data['serviceIcon']] ?? Icons.build_outlined,
                    color: AppColors.primary),
                ),
                const SizedBox(width: 12),

                //Service, Customer and Vehicle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppTextStyles.title),
                      const SizedBox(height: 3),
                      Text([customer, if(car.isNotEmpty) car].join(' · '),
                        style: AppTextStyles.small),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                //Request Status and Appointment Date
                Flexible(
                  fit: FlexFit.loose,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusChip(status: status),
                      const SizedBox(height: 6),
                      Text(date, style: AppTextStyles.small),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
