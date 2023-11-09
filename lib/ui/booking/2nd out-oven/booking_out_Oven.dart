import 'dart:async';
import 'package:dio/dio.dart';
import 'package:dry_material/tool/design.dart';
import 'package:dry_material/ui/mainboard.dart';
import 'package:flutter/material.dart';
import 'package:dry_material/tool/api.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:roundcheckbox/roundcheckbox.dart';
import 'package:vibration/vibration.dart';

class BookToTray extends StatefulWidget {
  const BookToTray({
    Key? key,
    required this.link_ID,
    required this.link_Name,
    required this.link_Level,
    required this.batch,
    required this.oven,
    required this.order,
  }) : super(key: key);

  final String link_ID;
  final String link_Name;
  final String link_Level;

  final String batch;
  final String oven;
  final String order;


  @override
  State<BookToTray> createState() => _BookToTrayState();
}

class _BookToTrayState extends State<BookToTray> with TickerProviderStateMixin {
  late Future<bool> callData; //TODO ไว้โหลด data เมื่อเข้ามาหน้านี้ทุกครั้ง

  var getQtyBatch_API;

  var api_type = "";
  var api_unit = "";
  var api_mat = "";

  var type = "";
  var nameMat = "";
  bool saveAnimation = false;
  int Valuee = 10;

  List<dynamic> testCheck = <dynamic>[];
  List<int> qtySelect = <int>[];
  List<bool?> checkList = <bool?>[];
  List<String> realname = <String>[];

  List<dynamic> saveList = <dynamic>[];
  List<String> realSaveList = <String>[];

  bool checkAll = false;

  bool api_finish = false;

  var logGetBatch;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    print("link_ID : " + widget.link_ID.toString());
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
    // print(widget.order);
    await getDryList();
    saveList = [checkList, qtySelect, testCheck];
  }

  //TODO - API Function--------------------------------------------------------------------------------
  getDryList() async {
    setState(() {
      realname.clear();
    });
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "Production_Order": widget.order,
        "Batchnumber": widget.batch,
        "Locker": widget.oven
      });
      response = await dio.post("getDryList", data: formData);
      var res = response.data;
      print("${res}");

      if (res.toString() == "empty") {
        setState(() {});
      } else {
        setState(() {
          // api_mat = res[0]["Partnumber"].toString();
          // api_unit = res[0]["Unit"].toString();
          // api_type = res[0]["Type"].toString();
          getQtyBatch_API = res;
        });


        for (var i in res) {
          setState(() {
            getUname(i["Username_In"].toString());
            print("i : " + i["Qty"].toString());
            testCheck.add(i);
            qtySelect.add(int.parse(i["Qty"].toString()));
            checkList.add(false);

          });
        }

        getType(res[0]["Material"].toString());
        getNameMat(res[0]["Material"].toString());

        print("qtySelect :  " + qtySelect.length.toString());

        setState(() {
          api_finish = true;
        });

        print("api_finish : " + api_finish.toString());
      }
    } on DioError catch (e) {
      print(e);
    }
  }

  getUname(String username) async{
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
        realname.add(res.toString());
      });
      print("${res}");
    } on DioError catch (e) {
      print(e);
    }
  }

  getType(String mat) async {
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "Material": mat,
      });
      response = await dio.post("getType", data: formData);
      var res = response.data;
      setState(() {
        type = res["Type_Name"].toString();
      });
      print("${res}");
    } on DioError catch (e) {
      print(e);
    }
  }

  getNameMat(String mat) async {
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "Material": mat,
      });
      response = await dio.post("getMatDescription", data: formData);
      var res = response.data;
      setState(() {
        nameMat = res["Material_Description"].toString();
      });
      print("${res}");
    } on DioError catch (e) {
      print(e);
    }
  }

  saveOutOven() async {
    print("saveTransition---------------");
    // print(saveList[0].toString());
    int index = 0;
    int sumSelect = 0;
    int indexCheck = 0;

    for (var ii in checkList) {
      if (ii.toString() == "true") {
        print("checkList : " + ii.toString());
        setState(() {
          sumSelect = indexCheck + 1;
        });
      }
      setState(() {
        indexCheck = indexCheck + 1;
      });
    }

    print("sumSelect : " + sumSelect.toString());
    if(sumSelect > 0){
      for (var i in saveList[0]) {
        // print(i);
        if (i == true) {
          // print("save index : " + index.toString() );
          ///Username_Out
          print("saveList : " + saveList[2][index]["ID"].toString().trim());

          ///Username_Out
          print("Username_Out : " + widget.link_ID);
          print("--------------------");

          try {
            Response response;
            Dio dio = Dio();
            dio.options.baseUrl = apiLink.urlAPI;
            // dio.options.connectTimeout = ToolUtility.timeout;
            // dio.options.receiveTimeout = ToolUtility.timeout;
            FormData formData = FormData.fromMap({
              "ID": saveList[2][index]["ID"].toString().trim(),
              "Username_Out": widget.link_ID.toUpperCase(),
              "Production_Order": widget.order,
              "Batchnumber": widget.batch,
              "Locker": widget.oven
            });
            response = await dio.post("updateDry", data: formData);
            var res = response.data;
            print("res : ${res}");

            setState(() {
              logGetBatch = res.toString();
              print("logGetBatch : " + logGetBatch);
            });

            //return;
          } on DioError catch (e) {
            print(e);
          }
        }
        print("checkList.length  : " + checkList.length.toString());
        print("sumSelect  : " + sumSelect.toString());
        print("index  : " + index.toString());
        if (checkList.length == index + 1) {
          print("sumSelect  : " + sumSelect.toString());
          print("index  : " + index.toString());
          setState(() {
            saveAnimation = true;
          });
          print("logGetBatch : ${logGetBatch}");
          if (logGetBatch == "empty") {
            print("Go to main");
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return MainBoard(
                    link_ID: widget.link_ID,
                    link_Name: widget.link_Name,
                    link_Level: widget.link_Level,
                    tabNumber: 1,
                    prodSearch: '',
                  );
                },
              ),
            );
          } else {
            print("no go d");
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return BookToTray(
                    link_Level: widget.link_Level,
                    link_Name: widget.link_Name,
                    link_ID: widget.link_ID,
                    batch: widget.batch,
                    oven: widget.oven,
                    order: widget.order,
                  );
                },
              ),
            );
          }
        }
        setState(() {
          index = index + 1;
        });
      }
    }else{
      dryerDialog(context);
    }

  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      // child: Text("AAAA"),
      child: showContent(context),
    );
  }

  Widget showContent(context) {
    return FutureBuilder(
      future: callData,
      builder: (context, snapshot) {
        if (snapshot.hasData && nameMat != "" && type != "") {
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
    print("Content");
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Stack(
        children: [
          (saveAnimation == true)
              ? loadContent()
              : Scaffold(
                  resizeToAvoidBottomInset: false,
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
                                tabNumber: 1,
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
                                padding: const EdgeInsets.only(bottom: 16.0),
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12.0),
                                      child: Column(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(8)),
                                                border: Border.all(
                                                    color: Colors.grey.shade200)),
                                            child: Column(
                                              children: [
                                                ClipRRect(
                                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                    ),
                                                    child: Padding(
                                                      padding: const EdgeInsets.all(16.0),
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Row(
                                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                            children: [
                                                              Text(
                                                                widget.order,
                                                                style: GoogleFonts.lato(
                                                                    textStyle:
                                                                    Theme.of(context)
                                                                        .textTheme
                                                                        .titleLarge,
                                                                    // color: Colors.red.shade400,
                                                                    color: ColorTheme.blue_2,
                                                                    fontSize: 18,
                                                                    fontWeight:
                                                                    FontWeight.w600,
                                                                    fontStyle:
                                                                    FontStyle.normal,
                                                                    letterSpacing: 1),
                                                              ),
                                                              Padding(
                                                                padding:
                                                                const EdgeInsets.only(
                                                                    left: 8.0),
                                                                child: Container(
                                                                  decoration: BoxDecoration(
                                                                      color: Colors.white,
                                                                      border: Border.all(
                                                                          color: Colors.grey
                                                                              .shade300),
                                                                      borderRadius:
                                                                      BorderRadius.all(
                                                                          Radius
                                                                              .circular(
                                                                              4))),
                                                                  child: Row(
                                                                    crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .center,
                                                                    children: [
                                                                      Text(
                                                                        "| ".toString(),
                                                                        style: GoogleFonts
                                                                            .lato(
                                                                            textStyle: Theme.of(
                                                                                context)
                                                                                .textTheme
                                                                                .titleLarge,
                                                                            // color: Colors.red.shade400,
                                                                            color: Colors
                                                                                .transparent,
                                                                            fontSize:
                                                                            16,
                                                                            fontWeight:
                                                                            FontWeight
                                                                                .w600,
                                                                            fontStyle:
                                                                            FontStyle
                                                                                .normal,
                                                                            letterSpacing:
                                                                            1),
                                                                      ),
                                                                      Text(
                                                                        "Production Order",
                                                                        style: GoogleFonts
                                                                            .lato(
                                                                            textStyle: Theme.of(
                                                                                context)
                                                                                .textTheme
                                                                                .titleLarge,
                                                                            // color: Colors.red.shade400,
                                                                            color: Colors
                                                                                .black54,
                                                                            fontSize:
                                                                            12,
                                                                            fontWeight:
                                                                            FontWeight
                                                                                .w400,
                                                                            fontStyle:
                                                                            FontStyle
                                                                                .normal,
                                                                            letterSpacing:
                                                                            0.5),
                                                                      ),
                                                                      Text(
                                                                        "| ".toString(),
                                                                        style: GoogleFonts
                                                                            .lato(
                                                                            textStyle: Theme.of(
                                                                                context)
                                                                                .textTheme
                                                                                .titleLarge,
                                                                            // color: Colors.red.shade400,
                                                                            color: Colors
                                                                                .transparent,
                                                                            fontSize:
                                                                            16,
                                                                            fontWeight:
                                                                            FontWeight
                                                                                .w600,
                                                                            fontStyle:
                                                                            FontStyle
                                                                                .normal,
                                                                            letterSpacing:
                                                                            1),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),

                                                            ],
                                                          ),

                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 12, top: 4),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(color: Colors.grey.shade200),
                                          borderRadius: BorderRadius.all(Radius.circular(8))
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    testCheck[0]["Material"],
                                                    style: GoogleFonts.lato(
                                                        textStyle:
                                                        Theme.of(context)
                                                            .textTheme
                                                            .titleLarge,
                                                        // color: Colors.red.shade400,
                                                        color: ColorTheme.blue_2,
                                                        fontSize: 18,
                                                        fontWeight:
                                                        FontWeight.w600,
                                                        fontStyle:
                                                        FontStyle.normal,
                                                        letterSpacing: 1),
                                                  ),
                                                  Padding(
                                                    padding:
                                                    const EdgeInsets.only(
                                                        left: 8.0),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                          color: Colors.white,
                                                          border: Border.all(
                                                              color: Colors.grey
                                                                  .shade300),
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius
                                                                  .circular(
                                                                  4))),
                                                      child: Row(
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                        children: [
                                                          Text(
                                                            "| ".toString(),
                                                            style: GoogleFonts
                                                                .lato(
                                                                textStyle: Theme.of(
                                                                    context)
                                                                    .textTheme
                                                                    .titleLarge,
                                                                // color: Colors.red.shade400,
                                                                color: Colors
                                                                    .transparent,
                                                                fontSize:
                                                                16,
                                                                fontWeight:
                                                                FontWeight
                                                                    .w600,
                                                                fontStyle:
                                                                FontStyle
                                                                    .normal,
                                                                letterSpacing:
                                                                1),
                                                          ),
                                                          Text(
                                                            type.toString(),
                                                            style: GoogleFonts
                                                                .lato(
                                                                textStyle: Theme.of(
                                                                    context)
                                                                    .textTheme
                                                                    .titleLarge,
                                                                // color: Colors.red.shade400,
                                                                color: Colors
                                                                    .black54,
                                                                fontSize:
                                                                12,
                                                                fontWeight:
                                                                FontWeight
                                                                    .w400,
                                                                fontStyle:
                                                                FontStyle
                                                                    .normal,
                                                                letterSpacing:
                                                                0.5),
                                                          ),
                                                          Text(
                                                            "| ".toString(),
                                                            style: GoogleFonts
                                                                .lato(
                                                                textStyle: Theme.of(
                                                                    context)
                                                                    .textTheme
                                                                    .titleLarge,
                                                                // color: Colors.red.shade400,
                                                                color: Colors
                                                                    .transparent,
                                                                fontSize:
                                                                16,
                                                                fontWeight:
                                                                FontWeight
                                                                    .w600,
                                                                fontStyle:
                                                                FontStyle
                                                                    .normal,
                                                                letterSpacing:
                                                                1),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 16,),
                                              Text(
                                                nameMat,
                                                overflow: TextOverflow.clip,
                                                style: GoogleFonts.lato(
                                                    textStyle:
                                                    Theme.of(context)
                                                        .textTheme
                                                        .titleLarge,
                                                    // color: Colors.red.shade400,
                                                    color: Colors.black87,
                                                    fontSize: 14,
                                                    fontWeight:
                                                    FontWeight.w400,
                                                    fontStyle:
                                                    FontStyle.normal,
                                                    letterSpacing: 1,
                                                  height: 1.5
                                                ),
                                              ),
                                              SizedBox(height: 4,),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),

                                    ClipRRect(
                                      borderRadius: BorderRadius.all(Radius.circular(8)),
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        physics: const BouncingScrollPhysics(),
                                        itemCount: testCheck.length,
                                        itemBuilder: (context, index) {
                                          return Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              border:
                                              (index == 0) ? null : Border(top: BorderSide(color: Colors.grey.shade200)),
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets.only(
                                                      top: 16,
                                                      left: 8.0,
                                                      right: 16),
                                                  child: SizedBox(
                                                    height: 20,
                                                    width: 20,
                                                    child: RoundCheckBox(
                                                      onTap: (selected) {
                                                        setState(() {
                                                          checkList[index] =
                                                              selected;
                                                        });
                                                        print("saveList : " +
                                                            saveList[2][index]
                                                            ["ID"]
                                                                .toString()
                                                                .trim());
                                                        print("ID : " +
                                                            testCheck[index]["ID"]
                                                                .toString());
                                                        print("checkList : ");
                                                        for (var i in checkList) {
                                                          print(i);
                                                        }
                                                      },
                                                      isChecked: checkList[index],
                                                      size: 60,
                                                      checkedColor:
                                                      Colors.blue.shade400,
                                                      uncheckedColor:
                                                      Colors.white,
                                                      checkedWidget: Icon(
                                                        Icons.check_rounded,
                                                        size: 16,
                                                        color: Colors.white,
                                                      ),
                                                      isRound: true,
                                                      border: Border.all(
                                                          color:
                                                          (checkList[index] ==
                                                              false)
                                                              ? Colors.grey
                                                              .shade400
                                                              : Colors.white,
                                                          width: 1.2),
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Padding(
                                                    padding:
                                                    const EdgeInsets.only(
                                                        top: 14.0,
                                                        bottom: 16.0,
                                                        right: 16),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                      children: [
                                                        Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              testCheck[index][
                                                              "Batchnumber"]
                                                              // i["Batchnumber"]
                                                                  .toString(),
                                                              style: GoogleFonts.lato(
                                                                  textStyle: Theme.of(
                                                                      context)
                                                                      .textTheme
                                                                      .titleLarge,
                                                                  color: Colors
                                                                      .black87,
                                                                  fontSize: 16,
                                                                  fontWeight: (checkList[
                                                                  index] ==
                                                                      false)
                                                                      ? FontWeight
                                                                      .w500
                                                                      : FontWeight
                                                                      .w600,
                                                                  fontStyle:
                                                                  FontStyle
                                                                      .normal,
                                                                  letterSpacing:
                                                                  0.4),
                                                            ),
                                                            // SizedBox(height: 8,),
                                                            // Text(
                                                            //   DateFormat(
                                                            //       "EEE  MM/dd/yyyy  (HH:mm:ss)")
                                                            //       .format(DateTime.fromMillisecondsSinceEpoch(
                                                            //       (((int.parse((testCheck[index]["Timestamp_In"]).replaceAll(RegExp(r'[^0-9]'), ''))) /
                                                            //           1000)
                                                            //           .round()) *
                                                            //           1000)),
                                                            //   style: GoogleFonts.lato(
                                                            //       textStyle: Theme.of(
                                                            //           context)
                                                            //           .textTheme
                                                            //           .titleLarge,
                                                            //       color: Colors
                                                            //           .black54,
                                                            //       fontSize: 14,
                                                            //       fontWeight:
                                                            //       FontWeight
                                                            //           .w400,
                                                            //       fontStyle:
                                                            //       FontStyle
                                                            //           .normal,
                                                            //       letterSpacing:
                                                            //       0.2),
                                                            // ),
                                                            SizedBox(height: 8,),
                                                            Text(
                                                              (realname.length == 0) ? "" : realname[index].toString(),
                                                              style: GoogleFonts.lato(
                                                                  textStyle: Theme.of(
                                                                      context)
                                                                      .textTheme
                                                                      .titleLarge,
                                                                  color: Colors
                                                                      .black54,
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                                  fontStyle:
                                                                  FontStyle
                                                                      .normal,
                                                                  letterSpacing:
                                                                  0.2),
                                                            ),
                                                          ],
                                                        ),
                                                        Row(
                                                          children: [
                                                            Text(
                                                              testCheck[index]
                                                              ["Qty"]
                                                                  .toString(),
                                                              // i["Qty"]
                                                              //     .toString(),
                                                              style: GoogleFonts.lato(
                                                                  textStyle: Theme.of(
                                                                      context)
                                                                      .textTheme
                                                                      .titleLarge,
                                                                  color: Colors
                                                                      .black87,
                                                                  fontSize: 16,
                                                                  fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                                  fontStyle:
                                                                  FontStyle
                                                                      .normal,
                                                                  letterSpacing:
                                                                  0.4),
                                                            ),
                                                            Text(
                                                              " " + "PC",
                                                              // api_unit,
                                                              style: GoogleFonts.lato(
                                                                  textStyle: Theme.of(
                                                                      context)
                                                                      .textTheme
                                                                      .titleLarge,
                                                                  color: Colors
                                                                      .black87,
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                                  fontStyle:
                                                                  FontStyle
                                                                      .normal,
                                                                  letterSpacing:
                                                                  0.4),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
                  floatingActionButton: FloatingActionButton(
                      backgroundColor: Color(0xff79DAE8),
                      onPressed: () {
                        //TODO - update
                        saveOutOven();
                      },
                      child: Icon(
                        Icons.save_outlined,
                        color: ColorTheme.bacColor,
                      )),
                ),
        ],
      ),
    );
  }

  Future<void> dryerDialog(BuildContext context) {
    Vibration.vibrate(duration: 500);
    final textScale = (MediaQuery.of(context).textScaleFactor >= 1)
        ? 1 / MediaQuery.of(context).textScaleFactor
        : MediaQuery.of(context).textScaleFactor;
    return showDialog(
        context: context,
        builder: (BuildContext builderContext) {
          _timer = Timer(Duration(milliseconds: 1500), () {
            Navigator.of(context).pop();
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
                  child: Text('Please select task',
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


  //TODO - block back
  Future<bool> _onWillPop() async {
    return false; //<-- SEE HERE
  }
}
