// Member 3 (Task 3) | Screen 9 | Widgets p. 20 | Firebase pp. 7, 10 | Review a request and assign an available mechanic.

import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/app_user.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../services/user_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/mechanic_select_card.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/section_label.dart';
import '../../widgets/layout/title_bar.dart';
import '../../widgets/status_chip.dart';
import '../../models/request_status.dart';

class AssignRequestScreen extends StatefulWidget
{
    //Selected Request ID
    final String requestId;

    //Constructor
    const AssignRequestScreen({
      super.key,
      required this.requestId,
    });

    State<AssignRequestScreen> createState() => _AssignRequestScreenState();
}

class _AssignRequestScreenState extends State<AssignRequestScreen>
{
    //Services
    final requestService = RequestService();
    final userService = UserService();

    //Request Stream
    late final Stream<ServiceRequest?> requestStream;

    //Active Mechanics
    late final Future<List<AppUser>> mechanics = userService.getActiveMechanics();

    //Selected Mechanics
    AppUser? selectedMechanic;

    //Mechanic Workload
    Stream<Map<String, int>>? workloadStream;
    String? workloadDay;

    void initState()
    {
        super.initState();

        //Get Selected Request
        requestStream = requestService.watchRequest(widget.requestId);
    }

    //Select Mechanic
    void selectMechanic(AppUser mechanic)
    {
        setState(() {
          selectedMechanic = mechanic;
        });
    }

    //Get Mechanic Workload for Requested Day
    Stream<Map<String, int>>? getWorkload(String day)
    {
        if(workloadDay != day)
        {
            workloadDay = day;

            //TODO: Connect Joanne's workload method
            //workloadStream = requestService.watchWorkload(day);
        }

        return workloadStream;
    }

    //Build Available Mechanics
    Widget buildMechanics(ServiceRequest request)
    {
        //Appointment Date
        final day = request.preferredAt.toDate().toLocal();

        return FutureBuilder<List<AppUser>>(
            future: mechanics,

            builder: (context, snapshot)
            {
                //Error
                if(snapshot.hasError)
                {
                    return const Text("Unable to load mechanics");
                }

                //Loading
                if(!snapshot.hasData)
                {
                    return const Center(
                        child: CircularProgressIndicator(),
                    );
                }

                //Filter Available Mechanics
                final availableMechanics = snapshot.data!.where((mechanic) {
                   return MechanicSelectCard.availableOn(
                       mechanic,
                       day,
                   );
                }).toList();

                //No Available Mechanics
                if(availableMechanics.isEmpty)
                {
                    return const Text("No available mechanics");
                }

                //Get Mechanic Workload
                final workload = getWorkload(request.preferredDay);

                //TODO: Workload Retrieval Pending
                if(workload == null)
                {
                    return const SizedBox.shrink();
                }

                return StreamBuilder<Map<String, int>>(
                  stream: workload,

                  builder: (context, workloadSnapshot)
                  {
                      //Error
                      if(workloadSnapshot.hasError)
                      {
                          return const Text("Unable to load workload");
                      }

                      //Loading
                      if(!workloadSnapshot.hasData)
                      {
                          return const Center(
                              child: CircularProgressIndicator(),
                          );
                      }

                      //Display Available Mechanics
                      return Column(
                          children: [
                              for(final mechanic in availableMechanics)
                                  Padding(
                                      padding: const EdgeInsets.only(bottom: 10),

                                      child: MechanicSelectCard(
                                          mechanic: mechanic,
                                          requestedDay: day,
                                          dayLabel: DateFormatter.shortDate(day),

                                          //Mechanic Workload
                                          jobCount: workloadSnapshot.data![mechanic.uid] ?? 0,

                                          //Check Selected Mechanic
                                          selected: selectedMechanic?.uid == mechanic.uid,

                                          //Select Mechanic
                                          onTap: () => selectMechanic(mechanic),
                                      ),
                                  )
                          ],
                      );
                  }
                );
            }
        );
    }

    Widget build(BuildContext context)
    {
        return Scaffold(
            body: SafeArea(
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

                        //Check Request Status
                        if(request.status != RequestStatus.newRequest)
                        {
                            return const Center(
                                child: Text("This request is no longer new"),
                            );
                        }

                        //Appointment Date
                        final day = request.preferredAt.toDate().toLocal();

                        return Padding(
                            padding: const EdgeInsets.all(20),

                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                    Expanded(
                                        child: ListView(
                                            children: [

                                                //TODO: Connect Joanne's TitleBar

                                                //Service Name
                                                PageHeading(
                                                    title: request.serviceName,
                                                ),

                                                const SizedBox(height: 16,),

                                                //Request Information
                                                InfoCard(
                                                    children: [
                                                        InfoRow(
                                                            icon: Icons.person_outline,
                                                            label: "Customer",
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
                                                            label: 'Address',
                                                            value: request.address.fullAddress,
                                                        ),

                                                        InfoRow(
                                                            icon: Icons.calendar_today_outlined,
                                                            label: 'Preferred date and time',
                                                            value: DateFormatter.appointmentDateTime(day),
                                                        ),
                                                    ],
                                                ),

                                                const SizedBox(height: 24,),

                                                //TODO: Connect SectionLabel

                                                //Available Mechanics
                                                buildMechanics(request),
                                            ],
                                        ),
                                    ),

                                    //Assignment Button
                                    PrimaryButton(
                                      text: selectedMechanic == null
                                        ? "Assign mechanic"
                                        : "Assign to ${selectedMechanic!.fullName.split(' ').first}",

                                      //TODO: Connect Joanne's assignment method
                                      onPressed: null,
                                    ),
                                ],
                            ),
                        );
                    }
                ),
            ),
        );
    }
}