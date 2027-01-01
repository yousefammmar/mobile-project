// Member 3 (Task 3) | Screen 12 | Widgets p. 23 | Firebase pp. 7, 10–11 | Team availability, workload and new mechanic accounts.

import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/app_user.dart';
import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../services/user_service.dart';
import '../../widgets/buttons/round_icon_button.dart';
import '../../widgets/cards/person_card.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/status_chip.dart';


class TeamScreen extends StatefulWidget
{
    const TeamScreen({super.key});

    State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen>
{
    //User Service
    final userService = UserService();

    //Mechanics
    late Future<List<AppUser>> mechanics;

    void initState()
    {
        super.initState();

        //Get All Mechanics
        mechanics = userService.getMechanics();
    }

    //Get Mechanic Availability
    String? getMechanicStatus(AppUser mechanic)
    {
        //Inactive Account
        if(!mechanic.active)
        {
            return null;
        }

        //Get Return Date
        final returnDate = DateTime.tryParse(
          mechanic.offUntil ?? '',
        );

        //Check if Mechanic is Off Today
        if(returnDate != null &&
            DateUtils.dateOnly(DateTime.now()).isBefore(
                DateUtils.dateOnly(returnDate)
            ))
        {
          return "off_today";
        }

        //TODO: Determine Availability Using Current Requests
        return null;
    }

    Widget build(BuildContext context)
    {
        return SafeArea(
          child: FutureBuilder<List<AppUser>>(
            future: mechanics,

            builder: (context, snapshot)
            {
                //Error
                if(snapshot.hasError)
                {
                  return const Center(
                    child: Text("Unable to load mechanics"),
                  );
                }

                //Loading
                if(!snapshot.hasData)
                {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                //Get Mechanics
                final team = snapshot.data!;

                return ListView(
                  padding: const EdgeInsets.all(20),

                  children: [
                    //Page Heading
                    PageHeading(
                        title: "Team",
                        subtitle: "${team.length} mechanics",

                        //Add Mechanic Button
                        trailing: RoundIconButton(
                          icon: Icons.add,
                          tooltip: "Add mechanic",

                          //TODO: Connect Mechanic Account Creation
                          onPressed: null,
                        ),
                    ),

                    const SizedBox(height: 24),

                    //No Mechanics
                    if(team.isEmpty)
                      const Text("No mechanics found"),

                    //Display Mechanics
                    for(final mechanic in team)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),

                        child: PersonCard(
                          fullName: mechanic.fullName,
                          subtitle: mechanic.phone,

                          //Mechanic Availability
                          status: getMechanicStatus(mechanic),
                        ),
                      ),
                  ],
                );
            },
          ),
        );
    }
}