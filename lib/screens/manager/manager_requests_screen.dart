// Member 3 (Task 3) | Screen 10 | Widgets p. 21 | Firebase p. 10 | Manager request list and status filters.

import 'package:flutter/material.dart';

import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/cards/request_card.dart';
import '../../widgets/filter_chip_row.dart';
import '../../widgets/layout/page_heading.dart';

class ManagerRequestsScreen extends StatefulWidget {
  //Selected filter
  final String selectedFilter;

  //Navigation and Filter Actions
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<String> onOpenRequest;

  //Constructor
  const ManagerRequestsScreen({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.onOpenRequest,
  });

  State<ManagerRequestsScreen> createState() => _ManagerRequestsScreenState();
}

class _ManagerRequestsScreenState extends State<ManagerRequestsScreen> {
  //Request Stream
  Stream<List<ServiceRequest>>? requests;

  void initState() {
    super.initState();

    //TODO: Connect RequestService when Joanne finishes it
    //requests = RequestService.watchRequests();
  }

  //Filter Requests
  List<ServiceRequest> filterRequests(List<ServiceRequest> allRequests) {
    //All Requests'
    if (widget.selectedFilter == 'all') {
      return allRequests;
    }

    //Requests Completed Today
    if (widget.selectedFilter == 'done_today') {
      return allRequests.where((request) {
        return request.status == RequestStatus.completed &&
            DateUtils.isSameDay(
              request.completedAt?.toDate().toLocal(),
              DateTime.now(),
            );
      }).toList();
    }

    //Filter by Request Status
    return allRequests.where((request) {
      return request.status.value == widget.selectedFilter;
    }).toList();
  }

  Widget build(BuildContext context) {
    //Available Request Filter
    final filters = {
      'all': 'All',
      'new': 'New',
      'assigned': 'Assigned',
      'in_progress': 'In progress',
      'completed': 'Completed',

      //Dashboard Shortcut
      if (widget.selectedFilter == 'done_today') 'done_today': 'Done today',
    };

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //Page Heading
            const PageHeading(title: 'Requests'),

            const SizedBox(height: 16),

            //Request Filters
            FilterChipRow(
              selected: widget.selectedFilter,
              options: filters,
              onChanged: widget.onFilterChanged,
            ),

            const SizedBox(height: 16),

            //Request List
            Expanded(
              child: requests == null
                  ? const SizedBox.shrink()
                  : StreamBuilder<List<ServiceRequest>>(
                      stream: requests,

                      builder: (context, snapshot) {
                        //Error
                        if (snapshot.hasError) {
                          return const Center(
                            child: Text("Unable to load requests"),
                          );
                        }

                        //Loading
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        //Apply Selected Filter
                        final filteredRequests = filterRequests(snapshot.data!)
                            .toList();

                        //Newest Requests First
                        filteredRequests.sort((a, b) {
                          final first =
                              a.createdAt?.millisecondsSinceEpoch ?? 0;
                          final second =
                              b.createdAt?.millisecondsSinceEpoch ?? 0;

                          return second.compareTo(first);
                        });

                        //Empty List
                        if (filteredRequests.isEmpty) {
                          return const Center(
                            child: Text('No matching requests'),
                          );
                        }

                        //Display Requests
                        return ListView.separated(
                          itemCount: filteredRequests.length,

                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),

                          itemBuilder: (context, index) {
                            //TODO: Connect Joanne's RequestCard
                            return const SizedBox.shrink();
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
