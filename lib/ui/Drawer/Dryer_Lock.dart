import 'dart:ffi';

import 'package:dio/dio.dart';
import 'package:dry_material/tool/design.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_dialogs/dialogs.dart';

import '../mainboard.dart';
import 'package:dry_material/tool/api.dart';

class DryerLock extends StatefulWidget {
  const DryerLock(
      {Key? key,
      required this.link_ID,
      required this.link_Name,
      required this.link_Level})
      : super(key: key);

  final String link_ID;
  final String link_Name;
  final String link_Level;

  @override
  State<DryerLock> createState() => _DryerLockState();
}

class _DryerLockState extends State<DryerLock> {
  late Future<bool> callData; //TODO ไว้โหลด data เมื่อเข้ามาหน้านี้ทุกครั้ง
  List<dynamic> dryerList = <dynamic>[];
  List<dynamic> QtyList = <dynamic>[];
  int grid = 0;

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
    await getDryer();
  }

  //TODO - API Function--------------------------------------------------------------------------------
  getDryer() async {
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({});
      response = await dio.post("getDryer", data: formData);
      var res = response.data;
      print("${res}");

      for (var i in res) {
        dryerList.add(i);
      }

      var aa = dryerList.length / 2;
      setState(() {
        grid = aa.ceil();
      });
      print("grid : " + grid.toString());
    } on DioError catch (e) {
      print(e);
    }
  }

  getQty() async {
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({});
      response = await dio.post("getDryer", data: formData);
      var res = response.data;
      print("${res}");

      for (var i in res) {
        setState(() {
          dryerList.add(i);
        });
      }
    } on DioError catch (e) {
      print(e);
    }
  }

  lockDryer(String dryer) async {
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({"dryer": dryer});
      response = await dio.post("updateDryer", data: formData);
      var res = response.data;
      print("${res}");

      //TODO => go to login Screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) {
            return DryerLock(
              link_ID: widget.link_ID,
              link_Name: widget.link_Name,
              link_Level: widget.link_Level,
            );
          },
        ),
      );
    } on DioError catch (e) {
      print(e);
    }
  }

  //TODO - block back
  Future<bool> _onWillPop() async {
    return false; //<-- SEE HERE
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: showContent(context),
    );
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

  Content() {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: SafeArea(
        child: Scaffold(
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
                        tabNumber: 0,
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
          body: GridView.count(
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: grid,
            shrinkWrap: true,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
            childAspectRatio: ((MediaQuery.of(context).size.width) /
                    (MediaQuery.of(context).size.height -
                        AppBar().preferredSize.height -
                        MediaQuery.of(context).padding.top)) *
                (2 / grid),
            children: List.generate(
              dryerList.length,
              (index) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: (dryerList[index]["Status"] == 1)
                        ? Color(0xffA5E3E0)
                        : Colors.red.shade300,
                  ),
                  // decoration: BoxDecoration(
                  //   color: (dryerList[index]["Status"] == 1) ? Color(0xffA5E3E0) : Colors.red.shade300,
                  //   //   border: (index < 2 && index % 2 == 0)? Border(
                  //   //     right: BorderSide(color: Colors.white, width: 0.8),
                  //   //     bottom: BorderSide(color: Colors.white, width: 0.8),
                  //   //   ) : (index < 2) ? Border(
                  //   //     bottom: BorderSide(color: Colors.white, width: 0.8),
                  //   //   )  : (index % 2 == 0) ? Border(
                  //   //     right: BorderSide(color: Colors.white, width: 0.8),
                  //   //   ) : Border(
                  //   //   right: BorderSide(color: Colors.white, width: 0),
                  //   //   bottom: BorderSide(color: Colors.white, width: 0),
                  //   // )
                  // ),
                  onPressed: () {
                    print(dryerList[index]["Dry_name"] +
                        " => ID : " +
                        dryerList[index]["ID"].toString());
                    signOutDialog(
                        context,
                        dryerList[index]["Dry_name"].toString().trim(),
                        dryerList[index]["Status"].toString().trim());
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // (dryerList[index]["Status"] == 1) ? Icon(MdiIcons.tumbleDryer, size: MediaQuery.of(context).size.width * 0.2, color: Colors.green.shade900,) : Icon(MdiIcons.tumbleDryerOff,size: MediaQuery.of(context).size.width * 0.2, color: Colors.white70,),
                      Stack(
                        children: [
                          Image.asset(
                            'assets/Images/15280_preview_rev_1.png',
                            height: MediaQuery.of(context).size.height * 0.2,
                          ),
                          Image.asset(
                            'assets/Images/15280_preview_rev_1.png',
                            height: MediaQuery.of(context).size.height * 0.2,
                            color: (dryerList[index]["Status"] == 1)
                                ? null
                                : Colors.black54,
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                        child: Text(
                          dryerList[index]["Dry_name"],
                          style: GoogleFonts.lato(
                              textStyle: Theme.of(context).textTheme.titleLarge,
                              color: (dryerList[index]["Status"] == 1)
                                  ? Colors.black87
                                  : Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontStyle: FontStyle.normal,
                              letterSpacing: 0.8),
                        ),
                      ),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: (dryerList[index]["Status"] == 1) ? Colors.white : Colors.black26
                        ),
                        onPressed: () {
                          signOutDialog(
                              context,
                              dryerList[index]["Dry_name"].toString().trim(),
                              dryerList[index]["Status"].toString().trim());
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(
                              top: 2.0, bottom: 2.0),
                          child: Text(
                            dryerList[index]["Qty"].toString() + " PC",
                            style: GoogleFonts.lato(
                                textStyle:
                                    Theme.of(context).textTheme.titleLarge,
                                color: (dryerList[index]["Status"] == 1)
                                    ? Colors.black87
                                    : Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                fontStyle: FontStyle.normal,
                                letterSpacing: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> signOutDialog(
      BuildContext context, String dryer, String Status) {
    final textScale = (MediaQuery.of(context).textScaleFactor >= 1)
        ? 1 / MediaQuery.of(context).textScaleFactor
        : MediaQuery.of(context).textScaleFactor;
    return Dialogs.materialDialog(
      color: Colors.white,
      msg: (Status == "1")
          ? 'Are you sure \nthat you want to lock ${dryer}'
          : 'Are you sure \nthat you want to unlock ${dryer}',
      msgStyle: GoogleFonts.lato(
          textStyle: Theme.of(context).textTheme.titleLarge,
          color: Colors.black87,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          fontStyle: FontStyle.normal,
          letterSpacing: 0.8),
      msgAlign: TextAlign.center,
      title: 'Lock Dryer',
      titleStyle: GoogleFonts.lato(
          textStyle: Theme.of(context).textTheme.titleLarge,
          color: Colors.amber,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          fontStyle: FontStyle.normal,
          letterSpacing: 0.8),
      lottieBuilder: Lottie.network(
        'https://assets8.lottiefiles.com/packages/lf20_Tkwjw8.json',
        frameRate: FrameRate.max,
      ),
      dialogWidth: 0.3,
      context: context,
      actions: [
        OutlinedButton.icon(
          label: Text(
            'Cancel',
            style: GoogleFonts.lato(
                textStyle: Theme.of(context).textTheme.titleLarge,
                color: Colors.grey.shade400,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.normal,
                letterSpacing: 0.8),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.grey,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(18.0))),
            side: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: Icon(
            Icons.cancel_rounded,
            size: 22,
          ),
        ),
        OutlinedButton.icon(
          label: Text(
            'Confirm',
            style: GoogleFonts.lato(
                textStyle: Theme.of(context).textTheme.titleLarge,
                color: Colors.black87,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.normal,
                letterSpacing: 0.8),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.black87,
            backgroundColor: Colors.amberAccent.shade200,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(18.0))),
            side: const BorderSide(color: Colors.black87, width: 1),
          ),
          onPressed: () {
            lockDryer(dryer);
          },
          icon: Icon(
            Icons.check_circle_rounded,
            color: Colors.black87,
            size: 22,
          ),
        ),
      ],
    );
  }
}
