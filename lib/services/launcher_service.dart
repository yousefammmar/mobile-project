// Member 4 (Task 4) | Screens 6, 15, 19 | Widgets pp. 17, 26, 30 | Call a mechanic or customer and open directions in the chosen app. | Shared with Yousef, Joanne

import 'package:url_launcher/url_launcher.dart';

import '../models/address.dart';
// IMPORTS

class LauncherService 
{
  //Phone Call Section

  //Open phone dialer 

  Future<bool> callPhone(String phone) async
  {
    //Remove Spaces and Formatting
    final phoneNumber = phone.replaceAll(
      RegExp(r'[\s().-]'),
      '',
    );
    //Validate Phone Number
    if(!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(phoneNumber))
    {
      return false;
    }

    //Create Phone URL
    final Uri url = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );

    return openUrl(url);
  }

  // هون احنا ما بنتصل مباشرة بالشخص
  // بنفتح تطبيق التلفون وبنحط الرقم
  // واليوزر هو اللي بقرر اذا بده يتصل او لا

  // NAVIGATION SECTION

  //Open Directions
  Future<bool> openDirections(Address address, {String ? navigationApp}) async
  {
    //Get Location Coordinates
    final location = address.geo;

    //Get Address Information
    final fullAddress =
    [
      address.house,
      address.street,
      address.area,
    ]
    .where((part) => part.trim().isNotEmpty)
    .join(', ');


    //Check Address
    if(location == null && fullAddress.isEmpty)
    {
      return false;
    }


    //Get Destination
    final String destination = location != null
        ? '${location.latitude},${location.longitude}'
        : fullAddress;


    // هون اذا كان عنا احداثيات للموقع
    // بنستخدمهم عشان يكون الموقع ادق
    // واذا ما كان عنا بنستخدم العنوان المكتوب


    //Waze
    if(navigationApp == 'waze')
    {
      final Uri wazeUrl = Uri.https(
        'www.waze.com',
        '/ul',
        {
          if(location != null)
            'll': destination
          else
            'q': destination,
          'navigate': 'yes',
        },
      );
      final opened = await openUrl(wazeUrl);
      if(opened)
      {
        return true;
      }
    }
    //Google Maps
    final Uri googleMapsUrl = Uri.https(
      'www.google.com',
      '/maps/dir/',
      {
        'api': '1',
        'destination': destination,
      },
    );

    return openUrl(googleMapsUrl);
  }
  


  // اذا الميكانيكي مختار Waze بنحاول نفتحه
  // واذا الرابط ما فتح بنجرب Google Maps
  // وبرضه Google Maps هو الخيار الافتراضي


  // URL SECTION

  //Open External Application

  Future<bool> openUrl(Uri url) async
  {
    try
    {
      return await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
    }
    catch(error)
    {
      return false;
    }
  }


  



}