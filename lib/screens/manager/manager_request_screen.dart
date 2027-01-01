// Member 3 (Task 3) | Screen 11 | Widgets p. 22 | Firebase p. 10 | View an in-progress request, assigned mechanic and timeline.

import 'package:flutter/material.dart';

import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/person_card.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/section_label.dart';
import '../../widgets/layout/title_bar.dart';
import '../../widgets/progress_timeline.dart';
import '../../widgets/status_chip.dart';


class ManagerRequestScreen extends StatefulWidget
{
    //Selected Request ID
    final String requestId;

    //Back Action
    final VoidCallback onBack;

    //Constructor
    const ManagerRequestScreen({
      super.key,
      required this.requestId,
      required this.onBack,
    });

    State<ManagerRequestScreen> createState() => _ManagerRequestScreenState();
}

class _ManagerRequestScreenState extends State<ManagerRequestScreen>
{
    //Request Service
    final requestService = RequestService();

    //Request Stream
    late final Stream<ServiceRequest?> requestStream;

    void initState()
    {
        super.initState();

        //Get Selected Request
        requestStream = requestService.watchRequest(widget.requestId);
    }

    Widget build(BuildContext context)
    {
        return SafeArea(
          child: StreamBuilder<ServiceRequest?>(
            stream: requestStream,

            builder: (context, snapshot)
            {
                //Error
                if(snapshot.hasError)
                {
                    return const Center(
                      child: Text("Unable to load request"),
                    );
                }

                //Loading
                if(snapshot.connectionState == ConnectionState.waiting)
                {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                }


                //Get Request Information
                final request = snapshot.data;

                //Request Not Found
                if(request == null)
                {
                    return const Center(
                      child: Text("Request not found"),
                    );
                }

                return ListView(
                  padding: const EdgeInsets.all(20),

                  children: [
                    //TODO: Connect TitleBar

                    //Service Name
                    PageHeading(
                      title: request.serviceName,
                    ),

                    const SizedBox(height: 24,),

                    //TODO: Connect SectionLabel

                    //Assigned Mechanic
                    if(request.mechanicName != null)
                      PersonCard(
                        fullName: request.mechanicName!,
                        subtitle: request.mechanicPhone ?? '',
                      ),

                    const SizedBox(height: 24,),

                    //TODO: Connect SectionLabel

                    //Request Information
                    InfoCard(
                      children: [
                        InfoRow(
                          icon: Icons.person_outline,
                          label: 'Customer',
                          value: request.customerName,
                        ),

                        InfoRow(
                          icon: Icons.directions_car_outlined,
                          label: "Vehicle",
                          value: '${request.vehicle.displayName} · '
                              '${request.vehicle.plate}',
                        ),

                        InfoRow(
                          icon: Icons.location_on_outlined,
                          label: "Address",
                          value: request.address.fullAddress,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    //TODO: Progress Timeline
                  ],
                );
            }
          ),
        );
    }
}