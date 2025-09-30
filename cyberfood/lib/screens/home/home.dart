import 'dart:convert';
import 'dart:io';

import 'package:cyberfood/components/cards/big/big_card_image_slide.dart';
import 'package:cyberfood/components/cards/big/restaurant_info_big_card.dart';
import 'package:cyberfood/components/section_title.dart';
import 'package:cyberfood/constants.dart';
import 'package:cyberfood/demoData.dart';
import 'package:cyberfood/screens/home/components/medium_card_list.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:geolocator/geolocator.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:permission_handler/permission_handler.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String location = "Loading...";
  
  @override
  void initState() {
    super.initState();
    checkLocationPermission(context);
  }

  //check location permission
  Future<void> checkLocationPermission(BuildContext context) async {
    final PermissionStatus status = await Permission.location.status;
    if (!status.isGranted) {
      showLocationDialog(context, false);
    } else if (status.isPermanentlyDenied) {      
      showLocationDialog(context, true);
    } else {
      RequestLocation();    
    }
  }
  
  void showLocationDialog(BuildContext context, bool forceSetting){
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,      
      title: 'Location Permission',
      desc: 'เพื่อให้แอพพลิเคชั่นทำงานได้อย่างถูกต้อง กรุณาอนุญาตให้แอพพลิเคชั่นเข้าถึงตำแหน่งของคุณ',      
      btnOkOnPress: () async {
        if(forceSetting){
          openAppSettings();
        }else{
          await Permission.location.onDeniedCallback((){
            Fluttertoast.showToast(msg: 'ไม่สามารถใช้งานแอพพลิเคชั่นได้ กรุณาตั้งค่าระบบเพื่อเปิดใช้งานตำแหน่ง');
            openAppSettings();
          }).onGrantedCallback((){
            RequestLocation();
          }).request();          
        }
      }
    ).show();
  }

  void RequestLocation() async {
    bool serviceEnabled;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }    
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high
    );
    String loc = await reverseSearchLocation(position.latitude, position.longitude);
    setState((){
      location = loc;
    });
  }

  Future<String> reverseSearchLocation(double lat, double lon) async {
    Response res = await get(
        Uri.parse(
            "https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lon&format=jsonv2&accept-language=th"),
        headers: {'Accept-Language': 'th'});
    dynamic json = jsonDecode(res.body);
    print(json);
    String output =
        "${json['name']}, ${json['address']['road']}";

    return output;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.food_bank_outlined),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Deliver to", style: TextStyle(fontSize: 12),),
            Text(location, style: TextStyle(fontSize: 16, color: Colors.black),)
          ],
        ),        
      ),
      body: SafeArea(                
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              const SizedBox(height: defaultPadding,),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal:defaultPadding),
                child: BigCardImageSlide(images: randomImageFromRestaurant()),
              ),
              const SizedBox(height: defaultPadding * 2,),
              SectionTitle(
                title: "Featured Partners", 
                press: () => print("user click")
              ),
              const SizedBox(height: defaultPadding,),
              const MediumCardList(),
              const SizedBox(height: defaultPadding * 2,),
              SectionTitle(
                title: "Best Pick", 
                press: () => print("user click")
              ),
              const SizedBox(height: defaultPadding,),
              const MediumCardList(),
              const SizedBox( height: defaultPadding * 2,),
              SectionTitle(
                title: "All Restaurant",
                press: () => {},
              ),
              Column(
                children: restaurants.map((rest){
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(defaultPadding, 0, defaultPadding, defaultPadding),
                    child: RestaurantInfoBigCard(
                      images: [rest["image"]],
                      deliveryTime: rest["deliveryTime"],
                      name: rest["name"],
                      rating: rest["rating"],
                      numOfRating: 300,
                      foodType: rest["type"],
                      press: () => {},
                    )
                  );
                }).toList(),            
              )
            ],
          ),
        )
      ) ,
    );
  }
}