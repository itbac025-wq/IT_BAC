import 'dart:async';

import 'package:dio/dio.dart';
import 'package:dry_material/tool/design.dart';
import 'package:dry_material/ui/Login/Scan_Qr_User.dart';
import 'package:dry_material/ui/mainboard.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:vibration/vibration.dart';
import 'package:dry_material/tool/api.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  var idTextField = TextEditingController();
  FocusNode _focus = FocusNode();
  var send_ID;
  var realname;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: SafeArea(
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Text("Version 2.0.0",
                          style: GoogleFonts.lato(
                              color: Colors.black45,
                              textStyle: Theme
                                  .of(context)
                                  .textTheme
                                  .titleLarge,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                              letterSpacing: 0.4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/Images/bac_logo_nontext.png',
                    height: MediaQuery
                        .of(context)
                        .size
                        .height * 0.23,
                    width: MediaQuery
                        .of(context)
                        .size
                        .height * 0.23,
                  ),
                  Text(
                    "BAC Dry Material",
                    style: GoogleFonts.lato(
                        color: ColorTheme.bacColor,
                        textStyle: Theme
                            .of(context)
                            .textTheme
                            .titleLarge,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.normal,
                        letterSpacing: 0.4),
                  ),
                  SizedBox(
                    height: 28,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 40.0, right: 40),
                    child: TextField(
                      // scrollPadding: EdgeInsets.only(
                      //     bottom: MediaQuery.of(context).size.height * 0.16),
                      readOnly: false,
                      controller: idTextField,
                      autofocus: true,
                      obscureText: false,
                      focusNode: _focus,
                      onTap: () {},
                      onSubmitted: (value) {
                        if (value
                            .toString()
                            .length < 6) {
                          // _showToast();
                        }
                        // idTextField.clear();
                        // setState(() {});
                      },
                      onChanged: (value) async {
                        setState(() {});
                        if (value.contains("|") == true) {
                          setState(() {
                            send_ID = value.split("|")[0].trim();
                            idTextField.text = send_ID;
                          });
                          print("send_ID : " + send_ID);
                          // getIdLevel();
                        }

                        if (value.length >= 6) {
                          print("value : " + value);

                          await checkLogin(idTextField.text.toUpperCase());

                        }
                      },
                      style:
                      TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        fillColor: Color(0xffF5F5F5),
                        filled: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.black26),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.black26),
                        ),
                        hintText: 'Employee ID',
                        hintStyle: GoogleFonts.lato(
                            textStyle: Theme
                                .of(context)
                                .textTheme
                                .titleLarge,
                            fontSize: 16,
                            fontWeight: FontWeight.w300,
                            fontStyle: FontStyle.normal,
                            letterSpacing: 0.4,
                            color: Colors.black38),
                        // labelText: 'Employee ID',
                        // labelStyle: TextStyle(
                        //   color: Colors.blue,
                        // ),
                        suffixIcon: Padding(
                          padding: EdgeInsets.only(right: 0.0),
                          child: IconButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) {
                                    return QrLogin();
                                  },
                                ),
                              );
                            },
                            icon: Icon(Icons.qr_code_rounded, color: Colors.black45),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // SizedBox(height: 60,)
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  showToast(String toastMassage) {
    Vibration.vibrate(duration: 500);
    Fluttertoast.showToast(
        msg: toastMassage,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 14.0);

    FocusScope.of(context).requestFocus(_focus);
  }

  checkLogin(String username) async {
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "username": username,
      });
      response = await dio.post("login", data: formData);
      var res = response.data;

      if (res.toString() == "1") {
       await getUname(username);
      } else {
        await showToast("Access Denied");
        idTextField.text = "";
      }


      print("${res}");
    } on DioError catch (e) {
      print(e);
    }
  }

  getUname(String username) async {
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "username": username,
      });
      response = await dio.post("getUserName", data: formData);
      var res = response.data;
      setState(() {
        realname = res.toString();
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) {
            return MainBoard(
              link_ID: idTextField.text,
              link_Name: realname,
              link_Level: "29",
              tabNumber: 0,
              prodSearch: '',
            );
          },
        ),
      );
      print("${res}");
    } on DioError catch (e) {
      print(e);
    }
  }

  //TODO - block back
  Future<bool> _onWillPop() async {
    return false; //<-- SEE HERE
  }
}
