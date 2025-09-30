import 'dart:io';

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:cyberfood/screens/auth/sign_in_screen.dart';
import 'package:cyberfood/screens/profile/capture.dart';
import 'package:cyberfood/screens/profile/profile_menu_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:cyberfood/constants.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:permission_handler/permission_handler.dart';

class Body extends StatefulWidget {
  const Body({super.key});

  @override
  State<Body> createState() => _BodyState();
}

class _BodyState extends State<Body> {

  bool isPictureTaken = false;
  String imagePath = "";

  void logout() {
    print("user click");
  }

  void requestCamera(BuildContext context) async {
    var status = await Permission.camera.status;
    if(!status.isGranted){
      await Permission.camera.onDeniedCallback((){
        //แสดงข้อความ
        Fluttertoast.showToast(msg: "ไม่สามารถถ่ายรูปภาพได้");
      }).onGrantedCallback((){
        takePhoto(context);
      }).request();
    }else if(status.isGranted){
      takePhoto(context);
    }else{
      Fluttertoast.showToast(msg: "ไม่สามารถถ่ายรูปได้");
    }
  }

  void takePhoto(BuildContext context) async{
    final res = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CameraPage()),
    );
    if(res != null){
      setState(() {
        imagePath = res;
        isPictureTaken = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: defaultPadding),
              Text("Account Settings",
                  style: Theme.of(context).textTheme.headlineMedium),
              Text(
                "Update your order details.",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              // Picture Profile
              Center(child: 
                InkWell(
                  onTap: (){ 
                    requestCamera(context);
                  },
                  child:
                    Ink(
                      height: 120,
                      width: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(60),
                      ),
                      child: Center(
                        child: isPictureTaken
                            ? Image.file(
                                File(imagePath),
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              )
                            : Icon(Icons.add_a_photo, size: 40, color: Colors.white,)
                      ),                  
                    ),
                )
              ),
              ProfileMenuCard(
                svgSrc: "assets/icons/share.svg",
                title: "Login",
                subTitle: "click here when you want login",
                press: (){
                  Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => const SignInScreen())
                  );
                },
              ),

              ProfileMenuCard(
                svgSrc: "assets/icons/share.svg",
                title: "Logout",
                subTitle: "click here when you want logout",
                press: logout,
              )
            ],
          ),
        ),
      ),
    );
  }
}
