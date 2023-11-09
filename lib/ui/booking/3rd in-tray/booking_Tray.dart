import 'dart:async';

import 'package:dio/dio.dart';
import 'package:dry_material/tool/design.dart';
import 'package:dry_material/ui/booking/3rd%20in-tray/QR_Tray.dart';
import 'package:dry_material/ui/mainboard.dart';
import 'package:flutter/material.dart';
import 'package:dry_material/tool/api.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:page_transition/page_transition.dart';
import 'package:roundcheckbox/roundcheckbox.dart';
import 'package:vibration/vibration.dart';

class InTray extends StatefulWidget {
  const InTray(
      {Key? key,
      required this.link_ID,
      required this.link_Name,
      required this.link_Level,
      required this.batch,
      required this.oven,
      required this.order, required this.scanTray
      })
      : super(key: key);

  final String link_ID;
  final String link_Name;
  final String link_Level;

  final String batch;
  final String oven;
  final String order;

  final String scanTray;

  @override
  State<InTray> createState() => _InTrayState();
}

class _InTrayState extends State<InTray> with TickerProviderStateMixin {
  late Future<bool> callData; //TODO ไว้โหลด data เมื่อเข้ามาหน้านี้ทุกครั้ง
  var idTextField = TextEditingController();
  FocusNode _focus = FocusNode();
  var getQtyBatch_API;

  // var api_type = "";
  // var api_unit = "";
  // var api_mat = "";

  var nameMat = "";
  var type = "";
  bool saveAnimation = false;
  int Valuee = 10;

  List<dynamic> testCheck = <dynamic>[];
  List<int> qtySelect = <int>[];
  List<bool?> checkList = <bool?>[];

  List<dynamic> saveList = <dynamic>[];
  List<String> realSaveList = <String>[];
  List<String> realname = <String>[];

  bool checkAll = false;

  bool api_finish = false;

  var logGetBatch;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    print("link_ID : " + widget.link_ID.toString());
    idTextField.text = widget.scanTray;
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
    await getTrayList();
    saveList = [checkList, qtySelect, testCheck];
  }

  //TODO - API Function--------------------------------------------------------------------------------
  getTrayList() async {
    setState(() {
      saveList.clear();
      checkList.clear();
      qtySelect.clear();
      testCheck.clear();
    });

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


    print("batch : " + widget.batch);
    print("order : " + widget.order);
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "Production_Order": widget.order,
        "Batchnumber": widget.batch,
      });
      response = await dio.post("testTray", data: formData);
      var res = response.data;
      print("${res}");

      // return;
      setState(() {
        logGetBatch = res;
      });

      print("logGetBatch : " + logGetBatch.toString());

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
            print("i : " + i["Qty"].toString());
            testCheck.add(i);
            qtySelect.add(int.parse(i["Qty"].toString()) - int.parse(i["Qty_2"].toString()));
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

  saveTransition() async {

    print("saveTransition---------------");
    // print(saveList[0].toString());
    int index = 0;
    int sumSelect = 0;
    int indexCheck = 0;

    for (var ii in checkList) {
      if (ii == true) {
        setState(() {
          sumSelect = indexCheck + 1;
        });
      }
      setState(() {
        indexCheck = indexCheck + 1;
      });
    }

    if(sumSelect > 0){
      setState(() {
        saveAnimation = true;
      });
      for (var i in saveList[0]) {
        // print(i);
        if (i == true) {
          // print("save index : " + index.toString() );

          ///Locker
          print(idTextField.text);

          ///Production_Order
          print(widget.order);

          ///Material
          print(saveList[2][index]["Material"].toString());

          ///Batchnumber
          print(saveList[2][index]["Batchnumber"].toString());

          ///Qty
          print(saveList[1][index].toString());

          ///Username_In
          print(widget.link_ID);
          print("--------------------");

          try {
            Response response;
            Dio dio = Dio();
            dio.options.baseUrl = apiLink.urlAPI;
            // dio.options.connectTimeout = ToolUtility.timeout;
            // dio.options.receiveTimeout = ToolUtility.timeout;
            FormData formData = FormData.fromMap({
              "Tray": idTextField.text.trim(),
              "Production_Order": widget.order.trim(),
              "Material": saveList[2][index]["Material"].toString().trim(),
              "Batchnumber": saveList[2][index]["Batchnumber"].toString().trim(),
              "Qty": saveList[1][index].toString().trim(),
              "Username_In": widget.link_ID.toString().trim(),
              "ID" : saveList[2][index]["ID"].toString().trim(),
              "skipp" : "0"
            });
            response = await dio.post("saveTray", data: formData);
            var res = response.data;
            print("res : ${res}");

            setState(() {});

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

          await getTrayList();
          print("logGetBatch : ${logGetBatch}");

          if (logGetBatch == "empty") {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return MainBoard(
                    link_ID: widget.link_ID,
                    link_Name: widget.link_Name,
                    link_Level: widget.link_Level, tabNumber: 2, prodSearch: '',
                  );
                },
              ),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return InTray(
                    link_ID: widget.link_ID,
                    link_Name: widget.link_Name,
                    link_Level: widget.link_Level, batch: widget.batch, oven: widget.oven, order: widget.order, scanTray: '',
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
      child: showContent(context)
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

  //TODO - block back
  Future<bool> _onWillPop() async {
    return false; //<-- SEE HERE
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
              :
          Scaffold(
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
                          tabNumber: 2, prodSearch: '',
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
                              padding: const EdgeInsets.fromLTRB(0,40,0,40),
                              child: TextField(
                                scrollPadding: EdgeInsets.only(
                                    bottom:
                                    MediaQuery.of(context).size.height * 0.16),
                                readOnly: (idTextField.text.length > 1) ?  true : false,
                                controller: idTextField,
                                focusNode: _focus,
                                autofocus: (idTextField.text.length > 0) ? false : true,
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
                                  print("idTextField.text.length : " + idTextField.text.length.toString());
                                  if(idTextField.text.length == 1){
                                    setState(() {
                                      idTextField.text = "";
                                      idTextField.clear();
                                    });
                                  }
                                  setState(() {});
                                },
                                style: TextStyle(
                                    color: Colors.black, fontWeight: FontWeight.w500),
                                decoration: InputDecoration(
                                  fillColor: Colors.white,
                                  filled: true,
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                                    borderSide: BorderSide(color: Colors.black26),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                                    borderSide: BorderSide(color: Colors.black26),
                                  ),
                                  hintText: 'Scan Tray',
                                  hintStyle: TextStyle(color: Colors.black38),
                                  // labelText: 'Employee ID',
                                  // labelStyle: TextStyle(
                                  //   color: Colors.blue,
                                  // ),
                                  suffixIcon: (idTextField.text.length > 0) ? GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          idTextField.text = "";
                                          idTextField.clear();
                                        });
                                        for (var i = 0 ; i < checkList.length; i++){
                                          setState(() {
                                            print("Add");
                                            checkList.add(false);
                                            checkList.removeAt(0);
                                          });
                                        }
                                      },
                                      child: Icon(Icons.clear_rounded,
                                          color: Colors.black45)) :GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          PageTransition(
                                              type: PageTransitionType.bottomToTop,
                                              child: QR_Tray(
                                                link_ID: widget.link_ID,
                                                link_Name: widget.link_Name,
                                                link_Level: widget.link_Level,
                                                batch: widget.batch, oven: widget.oven, order: widget.order,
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
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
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
                              padding: const EdgeInsets.only(bottom: 16.0, top :4),
                              child: Container(
                                decoration: BoxDecoration(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                                    border: Border.all(
                                        color: Colors.grey.shade200)),
                                child: Column(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white54,
                                        borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(8),
                                            topRight: Radius.circular(8)),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                            top: 12.0, bottom: 12.0, left: 20, right: 20),
                                        child:  Column(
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
                                                      color: Colors.black87,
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
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: testCheck.length,
                                      itemBuilder: (context, index) {
                                        return Container(
                                          decoration: BoxDecoration(
                                            color: (checkList[index] == false)
                                                ? Colors.white
                                                : ColorTheme.blueSkyTabColor,
                                            borderRadius:
                                            (index + 1 == checkList.length)
                                                ? BorderRadius.only(
                                                bottomLeft:
                                                Radius.circular(8),
                                                bottomRight:
                                                Radius.circular(8))
                                                : null,
                                            border: (index + 1 ==
                                                checkList.length)
                                                ? null
                                                : Border(
                                                bottom: BorderSide(
                                                    color:
                                                    (checkList[index] ==
                                                        false)
                                                        ? Colors.grey
                                                        .shade200
                                                        : Colors.white),
                                                top: BorderSide(
                                                    color:
                                                    (checkList[index] ==
                                                        false)
                                                        ? Colors.grey
                                                        .shade200
                                                        : Colors
                                                        .white)),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding:  EdgeInsets.only(
                                                    top: 16,
                                                    left: (idTextField.text.length > 0) ? 8.0 : 4,
                                                    right: 16),
                                                child:(idTextField.text.length > 0) ? SizedBox(
                                                  height: 20,
                                                  width: 20,
                                                  child:  RoundCheckBox(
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
                                                  )
                                                ) : Container()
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
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                            const EdgeInsets
                                                                .only(
                                                                bottom:
                                                                8.0),
                                                            child: Row(
                                                              children: [
                                                                Text(
                                                                  testCheck[index]
                                                                  [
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
                                                                      fontSize:
                                                                      16,
                                                                      fontWeight: (checkList[index] ==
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
                                                              ],
                                                            ),
                                                          ),
                                                          Row(
                                                            children: [
                                                              Text(
                                                          (int.parse(testCheck[index]
                                                                ["Qty"]
                                                                    .toString()) -
                                                              int.parse(testCheck[index]
                                                              ["Qty_2"]
                                                                  .toString())).toString(),
                                                                // i["Qty"]
                                                                //     .toString(),
                                                                style: GoogleFonts.lato(
                                                                    textStyle: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .titleLarge,
                                                                    color: Colors
                                                                        .black87,
                                                                    fontSize:
                                                                    16,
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
                                                                    fontSize:
                                                                    12,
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
                                                          )
                                                        ],
                                                      ),
                                                      (checkList[index] ==
                                                          false)
                                                          ? Container()
                                                          : Container(
                                                        decoration: BoxDecoration(
                                                            color: Colors
                                                                .white,
                                                            borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
                                                                    8)),
                                                            border: Border.all(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300)),
                                                        child:
                                                        NumberPicker(
                                                          selectedTextStyle: GoogleFonts.lato(
                                                              textStyle: Theme
                                                                  .of(
                                                                  context)
                                                                  .textTheme
                                                                  .titleLarge,
                                                              color: Colors
                                                                  .blue,
                                                              fontSize:
                                                              20,
                                                              fontWeight:
                                                              FontWeight
                                                                  .w700,
                                                              fontStyle:
                                                              FontStyle
                                                                  .normal,
                                                              letterSpacing:
                                                              1),
                                                          textStyle: GoogleFonts.lato(
                                                              textStyle: Theme.of(
                                                                  context)
                                                                  .textTheme
                                                                  .titleLarge,
                                                              color: Colors
                                                                  .black38,
                                                              fontSize:
                                                              14,
                                                              fontWeight:
                                                              FontWeight
                                                                  .w400,
                                                              fontStyle:
                                                              FontStyle
                                                                  .normal,
                                                              letterSpacing:
                                                              0.4),
                                                          value:
                                                          qtySelect[
                                                          index],
                                                          minValue: 1,
                                                          maxValue: int.parse(testCheck[index]
                                                          ["Qty"]
                                                              .toString()) -
                                                              int.parse(testCheck[index]
                                                              ["Qty_2"]
                                                                  .toString()),
                                                          step: 1,
                                                          // itemHeight: 100,
                                                          itemWidth: 40,
                                                          itemHeight: 32,
                                                          axis: Axis
                                                              .horizontal,
                                                          onChanged:
                                                              (value) {
                                                            setState(() {
                                                              qtySelect[
                                                              index] =
                                                                  value;
                                                            });
                                                            print(
                                                                "qtySelect update : ");
                                                            for (var i
                                                            in qtySelect) {
                                                              print(i);
                                                            }
                                                          },
                                                        ),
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
                                  ],
                                ),
                              ),
                            )

                          ],
                        ),
                      ],
                    ),
                  ),
                )),
            floatingActionButton: (idTextField.text.length == 0) ? null : FloatingActionButton(
                backgroundColor: Color(0xff79DAE8),
                onPressed: () {
                  //TODO - update
                  saveTransition();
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

  Future<void> dryerNotActiveDialog(BuildContext context) {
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
                  child: Text('This dryer is not active!',
                      style: TextStyle(
                        fontSize: textScale * 16,
                      ))),
            ),
          );
        }).then((val) {
      if (_timer.isActive) {
        _timer.cancel();
        setState(() {
        });
      }
    });
  }
}
