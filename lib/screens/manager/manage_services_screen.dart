// Member 3 (Task 3) | Screen 13 | Widgets p. 24 | Firebase p. 10 | Manager service list, switches and add action.

import 'package:flutter/material.dart';

import '../../models/service.dart';
import '../../services/catalog_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/service_switch_row.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/service_icon_tile.dart';

class ManageServicesScreen extends StatefulWidget
{
    const ManageServicesScreen({super.key});

    State<ManageServicesScreen> createState() => _ManageServicesScreenState();
}

class _ManageServicesScreenState extends State<ManageServicesScreen>
{
    //Catalog Service
    final catalogService = CatalogService();

    //Services Stream
    late final Stream<List<Service>> services;

    //Services Being Updated
    final Set<String> updatingServices = {};

    //Adding Service
    bool addingService = false;

    void initState()
    {
        super.initState();

        //Get All Services
        services = catalogService.watchServices();
    }

    //Enable or Disable Service
    Future<void> changeServiceStatus(Service service, bool enabled) async
    {
        //Prevent Multiple Updates
        if(updatingServices.contains(service.id))
        {
            return;
        }

        setState(() {
          updatingServices.add(service.id);
        });

        try
        {
            //Update Service in Firebase
            await catalogService.toggleService(service.id, enabled);
        }
        catch(error)
        {
            if(!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Unable to update service"),
              ),
            );
        }
        finally
        {
            if(mounted)
            {
                setState(() {
                  updatingServices.remove(service.id);
                });
            }
        }
    }

    //Add Service Form
    Future<Service?> showAddServiceForm(int sortOrder)
    {
        final formKey = GlobalKey<FormState>();

        String name = '';
        String? icon;
        int duration = 0;

        return showDialog<Service>(
          context: context,

          builder: (dialogContext)
          {
              return AlertDialog(
                title: const Text('Add Service'),
                scrollable: true,

                content: Form(
                  key: formKey,

                  child: Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      //Service Name
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Service name',
                        ),
                        validator: (value) {
                          if(value == null || value.trim().isEmpty)
                          {
                              return "Enter a service name";
                          }

                          return null;
                        },
                        onSaved: (value) => name = value!.trim(),
                      ),

                      const SizedBox(height: 16,),

                      //Service Icon
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Service icon',
                        ),
                        items: const [
                          DropdownMenuItem(value: 'oil', child: Text("Oil"),),
                          DropdownMenuItem(value: 'brakes', child: Text("Brakes")),
                          DropdownMenuItem(value: 'battery', child: Text("Battery")),
                          DropdownMenuItem(value: 'tires', child: Text("Tires")),
                          DropdownMenuItem(value: 'engine', child: Text("Engine")),
                          DropdownMenuItem(value: 'other', child: Text("Other")),
                        ],
                        onChanged: (value) => icon = value,
                        validator: (value) => value == null ? 'Select an icon' : null,
                      ),

                      const SizedBox(height: 16,),

                      //Service Duration
                      TextFormField(
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Duration (minutes)",
                        ),
                        validator: (value) {
                          final minutes = int.tryParse(value ?? '');

                          if(minutes == null || minutes <= 0)
                          {
                            return "Enter a valid duration";
                          }

                          return null;
                        },
                        onSaved: (value) => duration = int.parse(value!),
                      ),
                    ],
                  ),
                ),

                actions: [
                  //Cancel
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text("Cancel"),
                  ),

                  //Confirm
                  TextButton(
                    onPressed: ()
                    {
                        if(!formKey.currentState!.validate()) return;

                        formKey.currentState!.save();

                        Navigator.pop(
                          dialogContext,
                          Service(
                            id: '',
                            name: name,
                            icon: icon!,
                            durationMin: duration,
                            enabled: true,
                            sortOrder: sortOrder,
                          ),
                        );
                    },
                    child: const Text("Add"),
                  ),
                ],
              );
          }
        );
    }

    //Add New Service
    Future<void> addService(List<Service> serviceList) async
    {
        if(addingService) return;

        //Determine Next Sort Order
        int sortOrder = 0;

        for(final service in serviceList)
        {
            if(service.sortOrder >= sortOrder)
            {
                sortOrder = service.sortOrder + 1;
            }
        }

        //Open Add Service Form
        final newService = await showAddServiceForm(sortOrder);

        //Form Cancelled
        if(newService == null || !mounted) return;

        setState(() {
          addingService = true;
        });

        try
        {
          //Save Service in Firebase
          await catalogService.addService(newService);
        }
        catch(error)
        {
          if(!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Unable to add service"),
            ),
          );
        }
        finally
        {
          if(mounted)
          {
            setState(() {
              addingService = false;
            });
          }
        }
    }

    Widget build(BuildContext context)
    {
        return SafeArea(
          child: StreamBuilder<List<Service>>(
            stream: services,

            builder: (context, snapshot)
            {
              //Error
              if(snapshot.hasError)
              {
                  return const Center(
                    child: Text("Unable to load services"),
                  );
              }

              //Loading
              if(!snapshot.hasData)
              {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
              }

              //Get Services
              final serviceList = snapshot.data!;

              return Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    //Page Heading
                    const PageHeading(
                      title: 'Manage services',
                    ),

                    const SizedBox(height: 24,),

                    //Services List
                    Expanded(
                      child: ListView(
                        children: [
                          if(serviceList.isEmpty)
                            const Text("No services found"),

                          for(final service in serviceList)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),

                              child: ServiceSwitchRow(
                                service: service,

                                leading: ServiceIconTile(
                                  serviceKey: service.icon,
                                  size: 44,
                                ),

                                //Enable/Disable Service
                                onChanged: updatingServices.contains(service.id)
                                ? null
                                : (enabled) => changeServiceStatus(service, enabled),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16,),

                    //Add Service Button
                    PrimaryButton(
                      text: 'Add Service',
                      isLoading: addingService,
                      onPressed: addingService
                      ? null
                      : () => addService(serviceList),
                    ),
                    
                  ],
                ),
              );
            },
          ),
        );
    }
}