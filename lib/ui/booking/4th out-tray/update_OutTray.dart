import 'dart:async';

import 'package:dio/dio.dart';
import 'package:dry_material/ui/booking/4th%20out-tray/QR_Out_Tray.dart';
import 'package:dry_material/ui/mainboard.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:page_transition/page_transition.dart';
import 'package:dry_material/tool/api.dart';

import '../../../tool/design.dart';

class textOutTray extends StatefulWidget {
  const textOutTray(
      {Key? key,
      required this.link_ID,
      required this.link_Name,
      required this.link_Level,
      required this.Tray,
      required this.userNameUpdate, required this.prodOrder})
      : super(key: key);

  final String link_ID;
  final String link_Name;
  final String link_Level;

  final String Tray;
  final String userNameUpdate;

  final String prodOrder;

  @override
  State<textOutTray> createState() => _textOutTrayState();
}

class _textOutTrayState extends State<textOutTray> {
  var idTextField = TextEditingController();
  late Future<bool> callData; //TODO ไว้โหลด data เมื่อเข้ามาหน้านี้ทุกครั้ง
  FocusNode _focus = FocusNode();
  late Timer _timer;

  @override
  void initState() {
    super.initState();

    _LoadDataSession();
  }

  Future<bool> callDataMain() async {
    await main();
    return true;
  }

  _LoadDataSession() async {
    callData = callDataMain();
  }

  main() async {
    idTextField.text = widget.userNameUpdate;
    // if(idTextField.text.length > 1){
    //   updateTrayDialog(context, widget.userNameUpdate);
    // }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        // child: Text("AAAA"),
        child: showContent(context));
  }

  Widget showContent(context) {
    return FutureBuilder(
      future: callData,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Content();

          ///Show the content of the page if loading is completed.
        } else {
          return loadContent();

          ///Else loading not complete, Do it again.
        }
      },
    );
  }

  loadContent() {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: ColorTheme.bacColor,
        body: Center(
          child: LoadingAnimationWidget.newtonCradle(
            size: MediaQuery.of(context).size.width * 0.5,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  //TODO - block back
  Future<bool> _onWillPop() async {
    return false; //<-- SEE HERE
  }

  Content() {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Color(0xff79DAE8),
          elevation: 0.2,
          leading: GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return MainBoard(
                      link_Level: widget.link_Level,
                      link_Name: widget.link_Name,
                      link_ID: widget.link_ID,
                      tabNumber: 3,
                      prodSearch: '',
                    );
                  },
                ),
              );
            },
            child: Icon(
              Icons.arrow_back_ios_rounded,
              color: ColorTheme.bacColor,
            ),
          ),
          title: Text(
            'BAC Dry Material',
            style: GoogleFonts.lato(
                textStyle: Theme.of(context).textTheme.titleLarge,
                color: ColorTheme.bacColor,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.normal,
                letterSpacing: 0.8),
          ),
        ),
        body: SingleChildScrollView(
            child: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              shrinkWrap: true,
              children: [
                // for (var i in getQtyBatch_API)
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: TextField(
                        scrollPadding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).size.height * 0.16),
                        readOnly: false,
                        controller: idTextField,
                        focusNode: _focus,
                        autofocus: true,
                        obscureText: false,
                        onTap: () {},
                        onSubmitted: (value) {
                          if (value.toString().length < 6) {
                            // _showToast();
                          }
                          // idTextField.clear();
                          // setState(() {});
                        },
                        onChanged: (value) async {
                          print("idTextField.text.length : " +
                              idTextField.text.length.toString());
                          if (idTextField.text.length == 1) {
                            setState(() {
                              idTextField.text = "";
                              idTextField.clear();
                            });
                          } else if (idTextField.text.length > 1) {
                            setState(() {
                              idTextField.text = value
                                  .split("|")
                                  .first
                                  .toString()
                                  .toUpperCase();
                            });
                            await checkUser(value
                                .split("|")
                                .first
                                .toString()
                                .toUpperCase());
                          }
                          setState(() {});
                        },
                        style: TextStyle(
                            color: Colors.black, fontWeight: FontWeight.w500),
                        decoration: InputDecoration(
                          fillColor: Colors.white,
                          filled: true,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide: BorderSide(color: Colors.black26),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide: BorderSide(color: Colors.black26),
                          ),
                          hintText: 'scan employee card...',
                          hintStyle: TextStyle(color: Colors.black38),
                          // labelText: 'Employee ID',
                          // labelStyle: TextStyle(
                          //   color: Colors.blue,
                          // ),
                          suffixIcon: (idTextField.text.length > 0)
                              ? GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      idTextField.text = "";
                                      idTextField.clear();
                                    });
                                    print("idTextField.text.length : " +
                                        idTextField.text.length.toString());
                                  },
                                  child: Icon(Icons.clear_rounded,
                                      color: Colors.black45))
                              : GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      PageTransition(
                                          type: PageTransitionType.bottomToTop,
                                          child: QR_OutOutTray(
                                            link_ID: widget.link_ID,
                                            link_Name: widget.link_Name,
                                            link_Level: widget.link_Level,
                                            Tray: widget.Tray,
                                          ),
                                          inheritTheme: true,
                                          ctx: context),
                                    );
                                  },
                                  child: Icon(Icons.qr_code_rounded,
                                      color: Colors.black45)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        )),
      ),
    );
  }

  Future<void> updateTrayDialog(BuildContext context, String username) {
    final textScale = (MediaQuery.of(context).textScaleFactor >= 1)
        ? 1 / MediaQuery.of(context).textScaleFactor
        : MediaQuery.of(context).textScaleFactor;
    return Dialogs.materialDialog(
      color: Colors.white,
      msg: 'Confirm Transportation',
      msgStyle: TextStyle(fontSize: textScale * 18),
      msgAlign: TextAlign.center,
      titleStyle: TextStyle(
          fontSize: textScale * 22,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade700),
      lottieBuilder: Lottie.network(
        'https://assets9.lottiefiles.com/packages/lf20_Tkwjw8.json',
        frameRate: FrameRate.max,
      ),
      dialogWidth: 0.3,
      context: context,
      actions: [
        OutlinedButton.icon(
          label: Text(
            'Cancel',
            style: TextStyle(fontSize: textScale * 12),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.grey,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(18.0))),
            side: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
          onPressed: () {
            setState(() {
              idTextField.text == "";
              idTextField.clear();
            });

            Navigator.of(context).pop();
            FocusScope.of(context).requestFocus(_focus);
          },
          icon: Icon(
            Icons.cancel_rounded,
            size: 20,
          ),
        ),
        OutlinedButton.icon(
          label: Text(
            'Confirm',
            style: TextStyle(fontSize: textScale * 12, color: Colors.black87),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.black87,
            backgroundColor: const Color(0xFF89f7fe),
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(18.0))),
            side: const BorderSide(color: Colors.black87, width: 1),
          ),
          onPressed: () async {
            await updateProd(widget.Tray, username);
          },
          icon: Icon(
            Icons.check_circle_rounded,
            color: Colors.black87,
            size: 16,
          ),
        ),
      ],
    );
  }

  Future<void> checkUser(String userName) async {
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "username": userName.trim().toUpperCase(),
      });
      response = await dio.post("checkUser", data: formData);
      var res = response.data;
      print("${res}");

      if (res.toString() == "1") {
        updateTrayDialog(context, userName);
        // await updateProd(widget.Tray, userName);
      } else {
        dryerDialog(context);
        setState(() {
          idTextField.clear();
          idTextField.text = "";
        });
      }
    } on DioError catch (e) {
      print(e);
    }
  }

  Future<void> updateProd(String Trayy, String userName) async {
    try {
      print(widget.Tray);
      print(userName.trim().toUpperCase());
      print(widget.prodOrder);

      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "Tray": widget.Tray.trim(),
        "Username_Out": userName.trim().toUpperCase(),
        "Production_Order": widget.prodOrder.trim()
      });
      response = await dio.post("updateTray", data: formData);
      var res = response.data;
      print("${res}");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) {
            return MainBoard(
              link_ID: widget.link_ID,
              link_Name: widget.link_Name,
              link_Level: widget.link_Level,
              tabNumber: 3,
              prodSearch: '',
            );
          },
        ),
      );
    } on DioError catch (e) {
      print(e);
    }
  }

  Future<void> dryerDialog(BuildContext context) {
    final textScale = (MediaQuery.of(context).textScaleFactor >= 1)
        ? 1 / MediaQuery.of(context).textScaleFactor
        : MediaQuery.of(context).textScaleFactor;
    return showDialog(
        context: context,
        builder: (BuildContext builderContext) {
          _timer = Timer(Duration(seconds: 2), () {
            Navigator.of(context).pop();
            FocusScope.of(context).requestFocus(_focus);
          });
          return AlertDialog(
            backgroundColor: Colors.white,
            title: Center(
              child: Text(
                'Warning!',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade800,
                    fontSize: textScale * 22),
              ),
            ),
            content: SingleChildScrollView(
              child: Center(
                  child: Text('Access Denied!',
                      style: TextStyle(
                        fontSize: textScale * 16,
                      ))),
            ),
          );
        }).then((val) {
      if (_timer.isActive) {
        _timer.cancel();
      }
    });
  }
}
