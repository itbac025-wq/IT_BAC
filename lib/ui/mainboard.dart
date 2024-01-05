import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:dry_material/tool/api.dart';
import 'package:dry_material/tool/design.dart';
import 'package:dry_material/ui/booking/1st%20in-oven/Booking_Oven.dart';
import 'package:dry_material/ui/Login/Login_Screen.dart';
import 'package:dry_material/ui/booking/3rd%20in-tray/booking_Tray.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_dialogs/material_dialogs.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import 'Drawer/Dryer_Lock.dart';
import 'booking/2nd out-oven/booking_out_Oven.dart';
import 'booking/4th out-tray/QR_Out_Tray.dart';
import 'booking/4th out-tray/QR_Production.dart';
import 'booking/4th out-tray/update_OutTray.dart';
import 'booking/1st Spacial skip-dry/skipDry.dart';

class MainBoard extends StatefulWidget {
  const MainBoard(
      {Key? key,
      required this.link_ID,
      required this.link_Name,
      required this.link_Level,
      required this.tabNumber,
      required this.prodSearch})
      : super(key: key);
  final String link_ID;
  final String link_Name;
  final String link_Level;
  final int tabNumber;
  final String prodSearch;

  @override
  State<MainBoard> createState() => _MainBoardState();
}

class _MainBoardState extends State<MainBoard> {
  late Future<bool> callData; //TODO ไว้โหลด data เมื่อเข้ามาหน้านี้ทุกครั้ง
  int _selectedIndex = 0;

  var issueTextField = TextEditingController();
  FocusNode issuefocus = FocusNode();

  var dryTextField = TextEditingController();
  FocusNode dryfocus = FocusNode();

  var trayTextField = TextEditingController();
  FocusNode trayfocus = FocusNode();

  var ProdTextField = TextEditingController();
  FocusNode prodfocus = FocusNode();

  final scaffoldKey = GlobalKey<ScaffoldState>();
  List<String> traylistDrop = <String>[
    'All',
    'Tray 1',
    'Tray 2',
    'Tray 3',
    'Tray 4'
  ];

  // List<String> traylist = <String>['Tray 1', 'Tray 2', 'Tray 3', 'Tray 4'];
  var filterTay = "All";

  String _selectedDate = '';
  String _dateCount = '';
  String _range = '';
  String _rangeCount = '';

  List<Map<String, dynamic>> issueList = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> dryList = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> trayList = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> prodList = <Map<String, dynamic>>[];

  List<bool> itemVisibility = [];

  late Timer _timer;
  bool focused = false;

  final GlobalKey<ScaffoldState> issueScaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<ScaffoldState> dryScaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<ScaffoldState> trayScaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<ScaffoldState> prodScaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<LiquidPullToRefreshState> _refreshIndicatorKey =
      GlobalKey<LiquidPullToRefreshState>();
  static int refreshNum = 10; // number that changes when refreshed
  Stream<int> counterStream =
      Stream<int>.periodic(const Duration(seconds: 3), (x) => refreshNum);

  ScrollController? _scrollController;

  //TODO - Loading Screen Function--------------------------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    startTimer();
    _selectedIndex = widget.tabNumber;
    ProdTextField.text = widget.prodSearch.trim();
    print("tabNumber : " + widget.tabNumber.toString());
    _LoadDataSession();
    print("link_ID : " + widget.link_ID.toString());
    print("link_Name : " + widget.link_Name.toString());
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }

  void startTimer() {
    // Start a new timer that runs every 10 seconds
    _timer = Timer.periodic(Duration(seconds: 5), (Timer timer) {
      // Perform the refresh operation here
      if (dryList.length == 0) {
        setState(() {
          getDry("");
        });
      } else {}
    });
  }

  Future<bool> callDataMain() async {
    await main();
    return true;
  }

  _LoadDataSession() async {
    callData = callDataMain();
  }

  main() async {
    //TODO - Real---------------------------------------------------------------
    await getPlan("", "");
    await getDry("");
    await getTray("");
    await getProd(ProdTextField.text);
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    print("_selectedIndex :" + _selectedIndex.toString());
  }

  Future<void> _handleRefreshIssue() {
    final Completer<void> completer = Completer<void>();
    Timer(const Duration(seconds: 1), () {
      getPlan(issueTextField.text, "");
      completer.complete();
    });
    setState(() {
      refreshNum = Random().nextInt(100);
    });
    return completer.future.then<void>((_) {
      ScaffoldMessenger.of(issueScaffoldKey.currentState!.context).showSnackBar(
        SnackBar(
          content: const Text('Refresh complete'),
          action: SnackBarAction(
            label: 'RETRY',
            onPressed: () {
              _refreshIndicatorKey.currentState!.show();
            },
          ),
        ),
      );
    });
  }

  Future<void> _handleRefreshDry() {
    final Completer<void> completer = Completer<void>();
    Timer(const Duration(seconds: 1), () {
      getDry(dryTextField.text);
      completer.complete();
    });
    setState(() {
      refreshNum = Random().nextInt(100);
    });
    return completer.future.then<void>((_) {
      ScaffoldMessenger.of(dryScaffoldKey.currentState!.context).showSnackBar(
        SnackBar(
          content: const Text('Refresh complete'),
          action: SnackBarAction(
            label: 'RETRY',
            onPressed: () {
              _refreshIndicatorKey.currentState!.show();
            },
          ),
        ),
      );
    });
  }

  Future<void> _handleRefreshTray() {
    final Completer<void> completer = Completer<void>();
    Timer(const Duration(seconds: 1), () {
      getTray(trayTextField.text);
      completer.complete();
    });
    setState(() {
      refreshNum = Random().nextInt(100);
    });
    return completer.future.then<void>((_) {
      ScaffoldMessenger.of(trayScaffoldKey.currentState!.context).showSnackBar(
        SnackBar(
          content: const Text('Refresh complete'),
          action: SnackBarAction(
            label: 'RETRY',
            onPressed: () {
              _refreshIndicatorKey.currentState!.show();
            },
          ),
        ),
      );
    });
  }

  Future<void> _handleRefreshProd() {
    final Completer<void> completer = Completer<void>();
    Timer(const Duration(seconds: 1), () {
      getProd(ProdTextField.text);
      completer.complete();
    });
    setState(() {
      refreshNum = Random().nextInt(100);
    });
    return completer.future.then<void>((_) {
      ScaffoldMessenger.of(prodScaffoldKey.currentState!.context).showSnackBar(
        SnackBar(
          content: const Text('Refresh complete'),
          action: SnackBarAction(
            label: 'RETRY',
            onPressed: () {
              _refreshIndicatorKey.currentState!.show();
            },
          ),
        ),
      );
    });
  }

  void toggleItemVisibility(int index) {
    setState(() {
      itemVisibility[index] = !itemVisibility[index];
    });
  }

  //TODO - API Function--------------------------------------------------------------------------------
  Future<void> getPlan(String searchLetter, String searchDate) async {
    setState(() {
      issueList.clear();
    });
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "searchLetter": searchLetter.trim(),
        "searchDate": searchDate.split(" ").first.trim(),
      });
      response = await dio.post("getPlan", data: formData);
      var res = response.data;
      print("${res}");

      setState(() {
        issueList = List.from(res);
      });
    } on DioError catch (e) {
      print(e);
    }
  }

  Future<void> getDry(String searchLetter) async {
    setState(() {
      dryList.clear();
    });
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "searchLetter": searchLetter.trim(),
      });
      response = await dio.post("getDry", data: formData);
      var res = response.data;
      print("${res}");

      setState(() {
        dryList = List.from(res);
      });
    } on DioError catch (e) {
      print(e);
    }
  }

  Future<void> getTray(String searchLetter) async {
    print("getTray");
    setState(() {
      trayList.clear();
    });
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "searchLetter": searchLetter.trim(),
      });
      response = await dio.post("getTray", data: formData);
      var res = response.data;
      print("${res}");

      setState(() {
        trayList = List.from(res);
      });
    } on DioError catch (e) {
      print(e);
    }
  }

  Future<void> getProd(String searchLetter) async {
    setState(() {
      prodList.clear();
    });
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "searchLetter": searchLetter.trim(),
      });
      response = await dio.post("getProd", data: formData);
      var res = response.data;
      print("${res}");

      setState(() {
        prodList = List.from(res);
        itemVisibility = List.generate(prodList.length, (_) => true);
      });
    } on DioError catch (e) {
      print(e);
    }
  }

  Future<void> updateProd(String Trayy) async {
    setState(() {
      prodList.clear();
    });
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "Tray": Trayy.trim(),
        "Username_Out": widget.link_ID.trim().toUpperCase(),
      });
      response = await dio.post("updateTray", data: formData);
      var res = response.data;
      print("${res}");
    } on DioError catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return showContent(context);
  }

  Widget showContent(context) {
    return FutureBuilder(
      future: callData,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return defualt_Scaffold_Content();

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

  defualt_Scaffold_Content() {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: SafeArea(
        child: Scaffold(
          key: scaffoldKey,
          // backgroundColor: Colors.white,
          appBar: AppBar(
            centerTitle: true,
            automaticallyImplyLeading: false,
            backgroundColor: Color(0xff79DAE8),
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12.0, top: 12, bottom: 12),
              child: GestureDetector(
                onTap: () {
                  scaffoldKey.currentState?.openDrawer();
                },
                child: Image.asset(
                  'assets/Images/bac_logo_nontext.png',
                  color: ColorTheme.bacColor,
                ),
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
            actions: [
              (_selectedIndex == 0) ?  GestureDetector(
                onTap: () {
                  datePickerDialog(context);
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Icon(
                   MdiIcons.calendarFilter,
                    color: ColorTheme.bacColor,
                  ),
                ),
              ) : Container()
            ],
          ),
          body: (_selectedIndex == 0)
              ? Issue_Content_2()
              : (_selectedIndex == 1)
                  ? Dry_Content_2()
                  : (_selectedIndex == 2)
                      ? Tray_Content_2()
                      : Production_Content_2(),
          drawer: Drawer(
            elevation: 0,
            backgroundColor: Colors.grey[100],
            child: Column(
              children: [
                DrawerHeader(
                  child: Image.asset(
                    'assets/Images/bac_logo.png',
                  ),
                ),
                GestureDetector(
                  onTap: (){
                    //TODO => go to Dryer Lock Screen
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return DryerLock(
                              link_ID: widget.link_ID,
                              link_Name: widget.link_Name,
                              link_Level: widget.link_Level
                          );
                        },
                      ),
                    );
                  },
                  child: ListTile(
                    leading: Icon(MdiIcons.tumbleDryerOff),
                    title: Text(
                      "DRYER LOCK",
                      style: GoogleFonts.lato(
                          textStyle: Theme.of(context).textTheme.titleLarge,
                          color: Colors.black54,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.normal,
                          letterSpacing: 4),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    signOutDialog(context);
                  },
                  child: ListTile(
                    leading: Icon(Icons.logout),
                    title: Text(
                      "SIGNOUT",
                      style: GoogleFonts.lato(
                          textStyle: Theme.of(context).textTheme.titleLarge,
                          color: Colors.black54,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.normal,
                          letterSpacing: 4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: Colors.white,
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Icon(MdiIcons.clipboardTextOutline),
                label: 'Issue',
              ),
              BottomNavigationBarItem(
                icon: Icon(MdiIcons.tumbleDryer),
                label: 'Drying',
              ),
              BottomNavigationBarItem(
                icon: Icon(MdiIcons.trayArrowDown),
                label: 'Tray',
              ),
              BottomNavigationBarItem(
                icon: Icon(MdiIcons.trayArrowUp),
                label: 'Preparation',
              ),
            ],
            currentIndex: _selectedIndex,
            unselectedItemColor: Colors.black38,
            selectedItemColor: ColorTheme.blue_2,
            onTap: _onItemTapped,
          ),
        ),
      ),
    );
  }

  Issue_Content_2() {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(40),
          child: AppBar(
            centerTitle: true,
            automaticallyImplyLeading: false,
            backgroundColor: Color(0xff79DAE8),
            elevation: 0,
            flexibleSpace: Center(
              child: Row(
                children: [
                  Expanded(
                    flex: 12,
                    child: SizedBox(
                      height: 56,
                      child: Padding(
                        padding: const EdgeInsets.only(
                            bottom: 8, left: 16, right: 16),
                        child: FocusScope(
                          child: Focus(
                            onFocusChange: (focus) {
                              setState(() {
                                focused = !focused;
                              });
                              print("focus: $focused");
                            },
                            child: TextField(
                              keyboardType: TextInputType.number,
                              autofocus: false,
                              focusNode: issuefocus,
                              maxLines: 1,
                              controller: issueTextField,
                              textAlignVertical: TextAlignVertical.bottom,
                              obscureText: false,
                              style: TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14),
                              decoration: InputDecoration(
                                fillColor: Colors.white,
                                filled: true,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade200),
                                ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  size: 14,
                                ),
                                suffixIcon: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            issueTextField.text = "";
                                            getPlan("", "");
                                          });
                                        },
                                        child: Icon(
                                          Icons.clear_rounded,
                                          size: 14,
                                        ),
                                      ),
                                hintText: 'Search by production order...',
                                hintStyle: GoogleFonts.lato(
                                    textStyle:
                                        Theme.of(context).textTheme.titleLarge,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w300,
                                    fontStyle: FontStyle.normal,
                                    letterSpacing: 0.4,
                                    color: Colors.black38),
                              ),
                              onChanged: (value) {
                                getPlan(value, _selectedDate);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        drawer: Drawer(
          elevation: 0,
          backgroundColor: Colors.grey[100],
          child: Column(
            children: [
              DrawerHeader(
                child: Image.asset(
                  'assets/Images/bac_logo.png',
                ),
              ),
              GestureDetector(
                onTap: () {
                  signOutDialog(context);
                },
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text(
                    "SIGNOUT",
                    style: GoogleFonts.lato(
                        textStyle: Theme.of(context).textTheme.titleLarge,
                        color: Colors.black54,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.normal,
                        letterSpacing: 4),
                  ),
                ),
              ),
            ],
          ),
        ),
        key: issueScaffoldKey,
        body: LiquidPullToRefresh(
          animSpeedFactor: 2,
          backgroundColor: Colors.white,
          color: Color(0xff79DAE8),
          key: _refreshIndicatorKey,
          onRefresh: _handleRefreshIssue,
          showChildOpacityTransition: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: ListView.builder(
                physics: AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics()),
                shrinkWrap: true,
                itemCount: issueList.length,
                itemBuilder: (context, index) {
                  Map<String, dynamic> item = issueList[index];
                  return Padding(
                    padding: const EdgeInsets.only(
                        left: 16.0, right: 16, bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: 16.0,
                            left: 8,
                          ),
                          child: (_selectedDate == "") ? Text(
                            DateFormat("dd MMM yyyy").format(
                                DateFormat("M/d/yyyy")
                                    .parse(item["GroupDay"].toString())),
                            style: GoogleFonts.lato(
                                textStyle:
                                    Theme.of(context).textTheme.titleLarge,
                                color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                    .parse(item["GroupOrder"][0]["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                    .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                    .parse(DateTime.now().toString())) ==
                                    true)
                                    ? Colors.red.shade900
                                    : Colors.black38,
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                                fontStyle: FontStyle.normal,
                                letterSpacing: 0.2),
                          ) : Row(
                            children: [
                              GestureDetector(onTap: () async{
                                setState(() {
                                  _selectedDate = "";
                                });
                                await getPlan(issueTextField.text, "");
                              },child: Icon(MdiIcons.filterOff, color: Colors.black45,size: 18,)),
                              SizedBox(width: 8),
                              Text(
                                DateFormat("dd MMM yyyy").format(
                                  DateFormat("yyyy-MM-dd").parse(
                                      _selectedDate
                                          .toString()
                                          .split(" ")
                                          .first
                                          .trim()),
                                ),
                                style: GoogleFonts.lato(
                                    textStyle:
                                    Theme.of(context).textTheme.titleLarge,
                                    color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                        .parse(item["GroupOrder"][0]["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                        .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                        .parse(DateTime.now().toString())) ==
                                        true)
                                        ? Colors.red.shade900
                                        : Colors.black38,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w500,
                                    fontStyle: FontStyle.normal,
                                    letterSpacing: 0.2),
                              ),
                            ],
                          ),
                        ),
                        ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: item["GroupOrder"].length,
                          itemBuilder: (context, index_2) {
                            Map<String, dynamic> item_2 =
                                item["GroupOrder"][index_2];
                            return Ink(

                              decoration: BoxDecoration(
                                color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                            .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                            .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                    .parse(DateTime.now().toString())) ==
                                        true)
                                    ? Colors.red.shade200
                                    : Colors.white,
                                borderRadius: (index_2 == 0)
                                    ? (item["GroupOrder"].length.toString() ==
                                            "1")
                                        ? BorderRadius.only(
                                            topLeft: Radius.circular(8),
                                            topRight: Radius.circular(8),
                                            bottomLeft: Radius.circular(8),
                                            bottomRight: Radius.circular(8))
                                        : BorderRadius.only(
                                            topLeft: Radius.circular(8),
                                            topRight: Radius.circular(8))
                                    : (index_2 + 1 == item["GroupOrder"].length)
                                        ? BorderRadius.only(
                                            bottomLeft: Radius.circular(8),
                                            bottomRight: Radius.circular(8))
                                        : null,
                              ),
                              child: InkWell(
                                borderRadius: (index_2 == 0)
                                    ? (item["GroupOrder"].length.toString() ==
                                            "1")
                                        ? BorderRadius.only(
                                            topLeft: Radius.circular(8),
                                            topRight: Radius.circular(8),
                                            bottomLeft: Radius.circular(8),
                                            bottomRight: Radius.circular(8))
                                        : BorderRadius.only(
                                            topLeft: Radius.circular(8),
                                            topRight: Radius.circular(8))
                                    : (index_2 + 1 == item["GroupOrder"].length)
                                        ? BorderRadius.only(
                                            bottomLeft: Radius.circular(8),
                                            bottomRight: Radius.circular(8))
                                        : null,
                                splashColor: ColorTheme.blue_3.withOpacity(0.3),
                                // splashColor: Colors.red.shade50,
                                highlightColor: Colors.white.withOpacity(0.1),

                                child: GestureDetector(
                                  onTap: () {

                                    print("**Push booking -------------");
                                    print(item_2["GroupOrder"].toString());
                                    print(item_2["GroupMaterial"][0]["GroupMaterial"]["Material"].toString()
                                    );

                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) {
                                          return BookingOven(
                                            scanOven: '',
                                            order:
                                            item_2["GroupOrder"].toString(),
                                            link_Level: widget.link_Level,
                                            link_Name: widget.link_Name,
                                            link_ID: widget.link_ID,
                                            currentPage: '0',
                                            part: item_2["GroupMaterial"][0]["GroupMaterial"]["Material"].toString(),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 12.0, right: 12.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        border: (index_2 == 0)
                                            ? null
                                            : Border(
                                            top: BorderSide(
                                                color: Colors.grey
                                                    .shade200)),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(child: GestureDetector(
                                            onTap: (){
                                              print("Lock : " + item_2["GroupOrder"].toString());
                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) {
                                                    return SkipDry(
                                                      scanOven: '',
                                                      order:
                                                      item_2["GroupOrder"].toString(),
                                                      link_Level: widget.link_Level,
                                                      link_Name: widget.link_Name,
                                                      link_ID: widget.link_ID,
                                                      currentPage: '0',
                                                      part: item_2["GroupMaterial"][0]["GroupMaterial"]["Material"].toString(),
                                                    );
                                                  },
                                                ),
                                              );
                                            },
                                            child: Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    CircleAvatar(child:
                                                      Icon(MdiIcons.trayArrowDown,
                                                      color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                          .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                          .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                          .parse(DateTime.now().toString())) ==
                                                          true)
                                                          ? Colors.black54
                                                          : ColorTheme
                                                          .bacColor,
                                                      ),
                                                      backgroundColor: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                          .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                          .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                          .parse(DateTime.now().toString())) ==
                                                          true)
                                      ? Colors.white70
                                      : Color(0xff79DAE8),
                                                    )

                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),),
                                          Expanded(
                                            flex: 5,
                                            child: GestureDetector(
                                              onTap: () {

                                                print("**Push booking -------------");
                                                print(item_2["GroupOrder"].toString());
                                                print(item_2["GroupMaterial"][0]["GroupMaterial"]["Material"].toString()
                                                );

                                                Navigator.pushReplacement(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) {
                                                      return BookingOven(
                                                        scanOven: '',
                                                        order:
                                                        item_2["GroupOrder"].toString(),
                                                        link_Level: widget.link_Level,
                                                        link_Name: widget.link_Name,
                                                        link_ID: widget.link_ID,
                                                        currentPage: '0',
                                                        part: item_2["GroupMaterial"][0]["GroupMaterial"]["Material"].toString(),
                                                      );
                                                    },
                                                  ),
                                                );
                                              },
                                              child: Column(
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Padding(
                                                          padding: const EdgeInsets.only(
                                                              top: 12.0, bottom: 0.0),
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Expanded(
                                                                child: Text(
                                                                  item_2["GroupOrder"]
                                                                      .toString(),
                                                                  style: GoogleFonts.lato(
                                                                      textStyle:
                                                                          Theme.of(context)
                                                                              .textTheme
                                                                              .titleLarge,
                                                                      // color: Colors.red.shade400,
                                                                      color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                          .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                          .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                          .parse(DateTime.now().toString())) ==
                                                                          true)
                                                                          ? Colors.black54
                                                                          : ColorTheme
                                                                              .blue_2,
                                                                      fontSize: 18,
                                                                      fontWeight:
                                                                          FontWeight.w600,
                                                                      fontStyle:
                                                                          FontStyle.normal,
                                                                      letterSpacing: 1),
                                                                ),
                                                              ),
                                                              Expanded(
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .end,
                                                                  children: [
                                                                    Row(
                                                                      children: [

                                                                            Text(
                                                                              DateFormat("HH:mm").format(DateFormat(
                                                                                      "dd/MM/yyyy hh:mm:ss a")
                                                                                  .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())),
                                                                              style: GoogleFonts.lato(
                                                                                  textStyle:
                                                                                      Theme.of(context)
                                                                                          .textTheme
                                                                                          .titleLarge,
                                                                                  // color: Colors.red.shade400,
                                                                                  color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                                      .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                                      .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                                      .parse(DateTime.now().toString())) ==
                                                                                      true)
                                                                                      ? Colors.black54
                                                                                      : ColorTheme
                                                                                          .blue_2,
                                                                                  fontSize: 14,
                                                                                  fontWeight:
                                                                                      FontWeight.w500,
                                                                                  fontStyle:
                                                                                      FontStyle.normal,
                                                                                  letterSpacing: 1),
                                                                            ),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  ListView.builder(
                                                    physics: const BouncingScrollPhysics(),
                                                    shrinkWrap: true,
                                                    itemCount:
                                                        item_2["GroupMaterial"].length,
                                                    itemBuilder: (context, index_3) {
                                                      Map<String, dynamic> item_3 =
                                                          item_2["GroupMaterial"][0];
                                                      return Row(
                                                        children: [
                                                          Expanded(
                                                            child: Padding(
                                                              padding:
                                                                  const EdgeInsets.only(
                                                                top: 12.0,
                                                                bottom: 12.0,
                                                              ),
                                                              child: Row(
                                                                children: [
                                                                  Text(
                                                                    item_3["GroupMaterial"]["Material"]
                                                                        .toString(),
                                                                    style: GoogleFonts.lato(
                                                                        textStyle:
                                                                            Theme.of(context)
                                                                                .textTheme
                                                                                .titleLarge,
                                                                        color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                            .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                            .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                            .parse(DateTime.now().toString())) ==
                                                                            true)
                                                                            ? Colors.black54
                                                                            : Colors
                                                                                .black87,
                                                                        fontSize: 14,
                                                                        fontWeight:
                                                                            FontWeight.w400,
                                                                        fontStyle: FontStyle
                                                                            .normal,
                                                                        letterSpacing: 0.8),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .end,
                                                                      children: [
                                                                        Row(
                                                                          children: [
                                                                            Icon(
                                                                              Icons
                                                                                  .inventory_2_outlined,
                                                                              color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                                  .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                                  .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                                  .parse(DateTime.now().toString())) ==
                                                                                  true)
                                                                                  ? Colors
                                                                                      .black54
                                                                                  : ColorTheme
                                                                                      .blue_2,
                                                                              size: 16,
                                                                            ),
                                                                            SizedBox(width: 1,),
                                                                            Text(
                                                                              " " +
                                                                                  item_3["TotalQty"]
                                                                                      .toString(),
                                                                              style: GoogleFonts.lato(
                                                                                  textStyle: Theme.of(
                                                                                          context)
                                                                                      .textTheme
                                                                                      .titleLarge,
                                                                                  color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                                      .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                                      .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                                      .parse(DateTime.now().toString())) ==
                                                                                      true)
                                                                                      ? Colors
                                                                                          .black54
                                                                                      : ColorTheme
                                                                                          .blue_2,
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
                                                                            Text(
                                                                              " " + "PC ",
                                                                              style: GoogleFonts.lato(
                                                                                  textStyle: Theme.of(
                                                                                          context)
                                                                                      .textTheme
                                                                                      .titleLarge,
                                                                                  color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                                      .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                                      .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                                      .parse(DateTime.now().toString())) ==
                                                                                      true)
                                                                                      ? Colors
                                                                                          .black54
                                                                                      : ColorTheme
                                                                                          .blue_2,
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
                                                                        ),
                                                                        SizedBox(width: 4,),
                                                                        Row(
                                                                          children: [
                                                                            Icon(
                                                                              Icons
                                                                                  .timer_outlined,
                                                                              color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                                  .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                                  .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                                  .parse(DateTime.now().toString())) ==
                                                                                  true)
                                                                                  ? (item_2["GroupMaterial"][0]["Items"][0]["Dry_Hour"].toString() == "0") ? Colors.red.shade900
                                                                                  : Colors.black54: (item_2["GroupMaterial"][0]["Items"][0]["Dry_Hour"].toString() == "0") ? Colors.red.shade400 : ColorTheme
                                                                                  .blue_2,
                                                                              size: 16,
                                                                            ),
                                                                            SizedBox(width: 1,),
                                                                            Text(
                                                                              item_2["GroupMaterial"][0]["Items"][0]["Dry_Hour"].toString(),
                                                                              style: GoogleFonts.lato(
                                                                                  textStyle:
                                                                                  Theme.of(context)
                                                                                      .textTheme
                                                                                      .titleLarge,
                                                                                  // color: Colors.red.shade400,
                                                                                  color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                                      .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                                      .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                                      .parse(DateTime.now().toString())) ==
                                                                                      true)
                                                                                      ? (item_2["GroupMaterial"][0]["Items"][0]["Dry_Hour"].toString() == "0") ? Colors.red.shade900
                                                                                      : Colors.black54: (item_2["GroupMaterial"][0]["Items"][0]["Dry_Hour"].toString() == "0") ? Colors.red.shade400 : ColorTheme
                                                                                      .blue_2,
                                                                                  fontSize: 12,
                                                                                  fontWeight:
                                                                                  FontWeight.w500,
                                                                                  fontStyle:
                                                                                  FontStyle.normal,
                                                                                  letterSpacing: 0.4),
                                                                            ),
                                                                            Text(
                                                                              " " + "hr",
                                                                              style: GoogleFonts.lato(
                                                                                  textStyle:
                                                                                  Theme.of(context)
                                                                                      .textTheme
                                                                                      .titleLarge,
                                                                                  // color: Colors.red.shade400,
                                                                                  color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                                      .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                                      .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                                      .parse(DateTime.now().toString())) ==
                                                                                      true)
                                                                                      ? (item_2["GroupMaterial"][0]["Items"][0]["Dry_Hour"].toString() == "0") ? Colors.red.shade900
                                                                                      : Colors.black54: (item_2["GroupMaterial"][0]["Items"][0]["Dry_Hour"].toString() == "0") ? Colors.red.shade400 : ColorTheme
                                                                                      .blue_2,
                                                                                  fontSize: 12,
                                                                                  fontWeight:
                                                                                  FontWeight.w500,
                                                                                  fontStyle:
                                                                                  FontStyle.normal,
                                                                                  letterSpacing: 0.4),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(width: 4,),
                                                                        Row(
                                                                          children: [
                                                                            Icon(
                                                                              Icons
                                                                                  .thermostat,
                                                                              color:(DateFormat("M/d/yyyy HH:mm:ss a")
                                                                                  .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                                  .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                                  .parse(DateTime.now().toString())) ==
                                                                                  true)
                                                                                  ? Colors
                                                                                      .red
                                                                                      .shade900
                                                                                  : Colors
                                                                                      .red
                                                                                      .shade400,
                                                                              size: 16,
                                                                            ),
                                                                            SizedBox(width: 1,),
                                                                            Text(
                                                                              item_3["Items"][0]["Temperature"]
                                                                                  .toString(),
                                                                              style: GoogleFonts.lato(
                                                                                  textStyle: Theme.of(
                                                                                          context)
                                                                                      .textTheme
                                                                                      .titleLarge,
                                                                                  color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                                      .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                                      .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                                      .parse(DateTime.now().toString())) ==
                                                                                      true)
                                                                                      ? Colors
                                                                                          .red
                                                                                          .shade900
                                                                                      : Colors
                                                                                          .red
                                                                                          .shade400,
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
                                                                            Text(
                                                                              " " + "°C",
                                                                              style: GoogleFonts.lato(
                                                                                  textStyle: Theme.of(
                                                                                          context)
                                                                                      .textTheme
                                                                                      .titleLarge,
                                                                                  color: (DateFormat("M/d/yyyy HH:mm:ss a")
                                                                                      .parse(item_2["GroupMaterial"][0]["Items"][0]["Plan_Dry_Material_Time"].toString())
                                                                                      .isBefore(DateFormat("yyyy-MM-dd HH:mm:ss.SSS")
                                                                                      .parse(DateTime.now().toString())) ==
                                                                                      true)
                                                                                      ? Colors
                                                                                          .red
                                                                                          .shade900
                                                                                      : Colors
                                                                                          .red
                                                                                          .shade400,
                                                                                  fontSize:
                                                                                      12,
                                                                                  fontWeight:
                                                                                      FontWeight
                                                                                          .w300,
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
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                }),
          ),
        ),
      ),
    );
  }

  Dry_Content_2() {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(40),
          child: AppBar(
            centerTitle: true,
            automaticallyImplyLeading: false,
            backgroundColor: Color(0xff79DAE8),
            elevation: 0,
            flexibleSpace: Center(
              child: Row(
                children: [
                  Expanded(
                    flex: 12,
                    child: SizedBox(
                      height: 56,
                      child: Padding(
                        padding: const EdgeInsets.only(
                            bottom: 8, left: 16, right: 16),
                        child: FocusScope(
                          child: Focus(
                            onFocusChange: (focus) {
                              setState(() {
                                focused = !focused;
                              });
                              print("focus: $focused");
                            },
                            child: TextField(
                              keyboardType: TextInputType.number,
                              autofocus: false,
                              focusNode: dryfocus,
                              //TODO - Node
                              maxLines: 1,
                              controller: dryTextField,
                              //TODO - TextField Controller
                              textAlignVertical: TextAlignVertical.bottom,
                              obscureText: false,
                              style: TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14),
                              decoration: InputDecoration(
                                fillColor: Colors.white,
                                filled: true,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade200),
                                ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  size: 14,
                                ),
                                suffixIcon: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            dryTextField.text =
                                                ""; //TODO - TextField Controller
                                          });
                                          getDry("");
                                        },
                                        child: Icon(
                                          Icons.clear_rounded,
                                          size: 14,
                                        ),
                                      ),
                                hintText: 'Search by production order...',
                                hintStyle: GoogleFonts.lato(
                                    textStyle:
                                        Theme.of(context).textTheme.titleLarge,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w300,
                                    fontStyle: FontStyle.normal,
                                    letterSpacing: 0.4,
                                    color: Colors.black38),
                              ),
                              onChanged: (value) {
                                getDry(dryTextField.text);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        drawer: Drawer(
          elevation: 0,
          backgroundColor: Colors.grey[100],
          child: Column(
            children: [
              DrawerHeader(
                child: Image.asset(
                  'assets/Images/bac_logo.png',
                ),
              ),
              GestureDetector(
                onTap: () {
                  signOutDialog(context);
                },
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text(
                    "SIGNOUT",
                    style: GoogleFonts.lato(
                        textStyle: Theme.of(context).textTheme.titleLarge,
                        color: Colors.black54,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.normal,
                        letterSpacing: 4),
                  ),
                ),
              ),
            ],
          ),
        ),
        key: dryScaffoldKey,
        //TODO - Key
        body: LiquidPullToRefresh(
          animSpeedFactor: 2,
          backgroundColor: Colors.white,
          color: Color(0xff79DAE8),
          key: _refreshIndicatorKey,
          onRefresh: _handleRefreshDry,
          showChildOpacityTransition: true,
          child: Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: (dryList.length == 0)
                ? ListView.builder(
                    physics: AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics()),
                    shrinkWrap: true,
                    itemCount: 1, //TODO - List
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.65,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Center(
                                  child: Text(
                                    "Congratulations on a job well done!",
                                    style: GoogleFonts.lato(
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                        color: Colors.black38,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                        fontStyle: FontStyle.normal,
                                        letterSpacing: 0.2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Center(
                                  child: Lottie.network(
                                      'https://assets8.lottiefiles.com/packages/lf20_wjGXUyYZSf.json',
                                      frameRate: FrameRate.max,
                                      repeat: false),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    })
                : ListView.builder(
                    physics: AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics()),
                    shrinkWrap: true,
                    itemCount: dryList.length, //TODO - List
                    itemBuilder: (context, index) {
                      Map<String, dynamic> item = dryList[index]; //TODO - List
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                  bottom: 16.0, left: 24, right: 16),
                              child: Text(
                                item["Group"].toString().toUpperCase(),
                                style: GoogleFonts.lato(
                                    textStyle:
                                        Theme.of(context).textTheme.titleLarge,
                                    color: Colors.black38,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w500,
                                    fontStyle: FontStyle.normal,
                                    letterSpacing: 0.2),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                              ),
                              child: ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: item["GroupOrder"].length,
                                itemBuilder: (context, index_2) {
                                  Map<String, dynamic> item_2 =
                                      item["GroupOrder"][index_2];
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          border: (index_2 == 0)
                                              ? null
                                              : Border(
                                                  top: BorderSide(
                                                  color: Colors.grey.shade200,
                                                )),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                              top: 12.0,
                                              bottom: 12.0,
                                              left: 24,
                                              right: 24),
                                          child: Row(
                                            children: [
                                              Text(
                                                item_2["GroupOrder"].toString(),
                                                style: GoogleFonts.lato(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .titleLarge,
                                                    // color: Colors.red.shade400,
                                                    color: Colors.black87,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle: FontStyle.normal,
                                                    letterSpacing: 1),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            left: 12, right: 12, bottom: 8),
                                        child: ListView.builder(
                                          physics:
                                              const BouncingScrollPhysics(),
                                          shrinkWrap: true,
                                          itemCount:
                                              item_2["GroupBatch"].length,
                                          itemBuilder: (context, index_3) {
                                            Map<String, dynamic> item_3 =
                                                item_2["GroupBatch"][index_3];
                                            // print("item_3 : " +
                                            //     item_3.toString());
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 8.0),
                                              child: GestureDetector(
                                                onTap: () {
                                                  print(item_3["GroupBatch"]
                                                          .toString() +
                                                      " - " +
                                                      item["Group"].toString() +
                                                      " - " +
                                                      item_2["GroupOrder"]
                                                          .toString());

                                                  Navigator.pushReplacement(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) {
                                                        return BookToTray(
                                                          link_Level:
                                                              widget.link_Level,
                                                          link_Name:
                                                              widget.link_Name,
                                                          link_ID:
                                                              widget.link_ID,
                                                          batch: item_3[
                                                                  "GroupBatch"]
                                                              .toString(),
                                                          oven: item["Group"]
                                                              .toString(),
                                                          order: item_2[
                                                                  "GroupOrder"]
                                                              .toString(),
                                                        );
                                                      },
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(8)),
                                                    border: Border.all(
                                                        color: Colors
                                                            .grey.shade200),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors
                                                            .grey.shade200,
                                                        offset: Offset(0, 1),
                                                        // specifies the offset of the shadow
                                                        blurRadius: 4,
                                                        // determines the blur effect of the shadow
                                                        spreadRadius:
                                                            1, // determines the size of the shadow
                                                      ),
                                                    ],
                                                    // color: (DateFormat("MM/dd/yyyy hh:mm:ss a")
                                                    //     .parse(item_3["Items"][0][
                                                    // "Timestamp_In_Time"]
                                                    //     .toString())
                                                    //     .isBefore(DateTime.now()) ==
                                                    //     true) ? Colors.red.shade200 : Colors.white,
                                                    // border: (item_2["GroupBatch"].length == index_3+1) ? null : Border(bottom: BorderSide(color: Colors.grey.shade200))
                                                  ),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                      top: 12.0,
                                                      bottom: 12.0,
                                                    ),
                                                    child: Column(
                                                      children: [
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 12,
                                                                  right: 12),
                                                          child: Row(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Text(
                                                                    item_3["Items"][0]
                                                                            [
                                                                            "Material"]
                                                                        .toString(),
                                                                    style: GoogleFonts.lato(
                                                                        textStyle: Theme.of(context)
                                                                            .textTheme
                                                                            .titleLarge,
                                                                        color: ColorTheme
                                                                            .blue_2,
                                                                        fontSize:
                                                                            17,
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w700,
                                                                        fontStyle:
                                                                            FontStyle
                                                                                .normal,
                                                                        letterSpacing:
                                                                            0.2),
                                                                  ),
                                                                  SizedBox(
                                                                    height: 8,
                                                                  ),
                                                                  Text(
                                                                    item_3["GroupBatch"]
                                                                        .toString(),
                                                                    style: GoogleFonts.lato(
                                                                        textStyle: Theme.of(context)
                                                                            .textTheme
                                                                            .titleLarge,
                                                                        color: Colors
                                                                            .black54,
                                                                        fontSize:
                                                                            16,
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w500,
                                                                        fontStyle:
                                                                            FontStyle
                                                                                .normal,
                                                                        letterSpacing:
                                                                            0.2),
                                                                  ),
                                                                ],
                                                              ),
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .end,
                                                                children: [
                                                                  Text(
                                                                    item_3["TotalQty"]
                                                                        .toString(),
                                                                    style: GoogleFonts.lato(
                                                                        textStyle: Theme.of(context)
                                                                            .textTheme
                                                                            .titleLarge,
                                                                        color: ColorTheme
                                                                            .blue_2,
                                                                        fontSize:
                                                                            17,
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w700,
                                                                        fontStyle:
                                                                            FontStyle
                                                                                .normal,
                                                                        letterSpacing:
                                                                            0.2),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 4,
                                                                  ),
                                                                  Text(
                                                                    "PC",
                                                                    style: GoogleFonts.lato(
                                                                        textStyle: Theme.of(context)
                                                                            .textTheme
                                                                            .titleLarge,
                                                                        color: ColorTheme
                                                                            .blue_2,
                                                                        fontSize:
                                                                            15.5,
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
                                                            ],
                                                          ),
                                                        ),
                                                        ListView.builder(
                                                          physics:
                                                              const BouncingScrollPhysics(),
                                                          shrinkWrap: true,
                                                          itemCount:
                                                              item_3["Items"]
                                                                  .length,
                                                          itemBuilder: (context,
                                                              index_4) {
                                                            Map<String, dynamic>
                                                                item_4 =
                                                                item_3["Items"]
                                                                    [index_4];
                                                            return Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                          .only(
                                                                      top:
                                                                          12.0),
                                                              child: Container(
                                                                decoration: BoxDecoration(
                                                                    border: Border(
                                                                        top: BorderSide(
                                                                            color:
                                                                                Colors.grey.shade200))),
                                                                child: Padding(
                                                                  padding: const EdgeInsets
                                                                          .only(
                                                                      top: 8.0,
                                                                      left: 12,
                                                                      right:
                                                                          12),
                                                                  child: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .spaceBetween,
                                                                    children: [

                                                                      // Text(
                                                                      //   DateFormat("EEE  MM/dd/yyyy  (HH:mm)")
                                                                      //       .format(DateFormat("MM/dd/yyyy hh:mm:ss a").parse(item_4["Timestamp_In_Time"].toString())),
                                                                      //   style: GoogleFonts.lato(
                                                                      //       textStyle: Theme.of(context)
                                                                      //           .textTheme
                                                                      //           .titleLarge,
                                                                      //       color: Colors
                                                                      //           .black54,
                                                                      //       fontSize:
                                                                      //       12,
                                                                      //       fontWeight:
                                                                      //       FontWeight.w400,
                                                                      //       fontStyle: FontStyle.normal,
                                                                      //       letterSpacing: 0.2),
                                                                      // ),
                                                                      Text(
                                                                        item_4["Name_In"].toString().toUpperCase(),
                                                                        style: GoogleFonts.lato(
                                                                            textStyle: Theme.of(context)
                                                                                .textTheme
                                                                                .titleLarge,
                                                                            color: Colors
                                                                                .black54,
                                                                            fontSize:
                                                                            12,
                                                                            fontWeight:
                                                                            FontWeight.w400,
                                                                            fontStyle: FontStyle.normal,
                                                                            letterSpacing: 0.2),
                                                                      ),
                                                                      Text(
                                                                        item_4["Qty"]
                                                                            .toString() + "  PC",
                                                                        style: GoogleFonts.lato(
                                                                            textStyle: Theme.of(context)
                                                                                .textTheme
                                                                                .titleLarge,
                                                                            color: Colors
                                                                                .black54,
                                                                            fontSize:
                                                                            12,
                                                                            fontWeight:
                                                                            FontWeight.w400,
                                                                            fontStyle: FontStyle.normal,
                                                                            letterSpacing: 0.2),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
          ),
        ),
      ),
    );
  }

  Tray_Content_2() {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(40),
          child: AppBar(
            centerTitle: true,
            automaticallyImplyLeading: false,
            backgroundColor: Color(0xff79DAE8),
            elevation: 0,
            flexibleSpace: Center(
              child: Row(
                children: [
                  Expanded(
                    flex: 12,
                    child: SizedBox(
                      height: 56,
                      child: Padding(
                        padding: const EdgeInsets.only(
                            bottom: 8, left: 16, right: 16),
                        child: FocusScope(
                          child: Focus(
                            onFocusChange: (focus) {
                              setState(() {
                                focused = !focused;
                              });
                              print("focus: $focused");
                            },
                            child: TextField(
                              keyboardType: TextInputType.number,
                              autofocus: false,
                              focusNode: trayfocus,
                              //TODO - Node
                              maxLines: 1,
                              controller: trayTextField,
                              //TODO - TextField Controller
                              textAlignVertical: TextAlignVertical.bottom,
                              obscureText: false,
                              style: TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14),
                              decoration: InputDecoration(
                                fillColor: Colors.white,
                                filled: true,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade200),
                                ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  size: 14,
                                ),
                                suffixIcon: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            trayTextField.text =
                                                ""; //TODO - TextField Controller
                                            getTray("");
                                          });
                                        },
                                        child: Icon(
                                          Icons.clear_rounded,
                                          size: 14,
                                        ),
                                      ),
                                hintText: 'Search by production order...',
                                hintStyle: GoogleFonts.lato(
                                    textStyle:
                                        Theme.of(context).textTheme.titleLarge,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w300,
                                    fontStyle: FontStyle.normal,
                                    letterSpacing: 0.4,
                                    color: Colors.black38),
                              ),
                              onChanged: (value) {
                                getTray(trayTextField.text);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        drawer: Drawer(
          elevation: 0,
          backgroundColor: Colors.grey[100],
          child: Column(
            children: [
              DrawerHeader(
                child: Image.asset(
                  'assets/Images/bac_logo.png',
                ),
              ),
              GestureDetector(
                onTap: () {
                  signOutDialog(context);
                },
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text(
                    "SIGNOUT",
                    style: GoogleFonts.lato(
                        textStyle: Theme.of(context).textTheme.titleLarge,
                        color: Colors.black54,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.normal,
                        letterSpacing: 4),
                  ),
                ),
              ),
            ],
          ),
        ),
        key: trayScaffoldKey,
        //TODO - Key
        body: LiquidPullToRefresh(
          animSpeedFactor: 2,
          backgroundColor: Colors.white,
          color: Color(0xff79DAE8),
          key: _refreshIndicatorKey,
          onRefresh: _handleRefreshTray,
          showChildOpacityTransition: true,
          child: Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: (trayList.length == 0)
                ? ListView.builder(
                    physics: AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics()),
                    shrinkWrap: true,
                    itemCount: 1, //TODO - List
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.65,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Center(
                                  child: Text(
                                    "Congratulations on a job well done!",
                                    style: GoogleFonts.lato(
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                        color: Colors.black38,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                        fontStyle: FontStyle.normal,
                                        letterSpacing: 0.2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Center(
                                  child: Lottie.network(
                                      'https://assets8.lottiefiles.com/packages/lf20_wjGXUyYZSf.json',
                                      frameRate: FrameRate.max,
                                      repeat: false),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    })
                : ListView.builder(
                    physics: AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics()),
                    shrinkWrap: true,
                    itemCount: trayList.length, //TODO - List
                    itemBuilder: (context, index) {
                      Map<String, dynamic> item = trayList[index]; //TODO - List
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                  bottom: 16.0, left: 24, right: 16),
                              child: Text(
                                item["GroupOrder"].toString().toUpperCase(),
                                style: GoogleFonts.lato(
                                    textStyle:
                                        Theme.of(context).textTheme.titleLarge,
                                    color: Colors.black38,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w500,
                                    fontStyle: FontStyle.normal,
                                    letterSpacing: 0.2),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.only(left: 16.0, right: 16),
                              child: ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: item["GroupBatch"].length,
                                itemBuilder: (context, index_2) {
                                  Map<String, dynamic> item_2 =
                                      item["GroupBatch"][index_2];
                                  print("item_3 : " + item_2.toString());
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: GestureDetector(
                                      onTap: () {
                                        print(item_2["GroupBatch"].toString() +
                                            " - " +
                                            "XXX"
                                                " - " +
                                            item["GroupOrder"].toString());

                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) {
                                              return InTray(
                                                link_Level: widget.link_Level,
                                                link_Name: widget.link_Name,
                                                link_ID: widget.link_ID,
                                                batch: item_2["GroupBatch"]
                                                    .toString(),
                                                oven: item["Group"].toString(),
                                                order: item["GroupOrder"]
                                                    .toString(),
                                                scanTray: '',
                                              );
                                            },
                                          ),
                                        );
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(8)),
                                          border: Border.all(
                                              color: Colors.grey.shade200),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.grey.shade200,
                                              offset: Offset(0, 1),
                                              // specifies the offset of the shadow
                                              blurRadius: 4,
                                              // determines the blur effect of the shadow
                                              spreadRadius:
                                                  1, // determines the size of the shadow
                                            ),
                                          ],
                                          // color: (DateFormat("MM/dd/yyyy hh:mm:ss a")
                                          //     .parse(item_3["Items"][0][
                                          // "Timestamp_In_Time"]
                                          //     .toString())
                                          //     .isBefore(DateTime.now()) ==
                                          //     true) ? Colors.red.shade200 : Colors.white,
                                          // border: (item_2["GroupBatch"].length == index_3+1) ? null : Border(bottom: BorderSide(color: Colors.grey.shade200))
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            top: 12.0,
                                            bottom: 12.0,
                                          ),
                                          child: Column(
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 12, right: 12),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          item_2["Items"][0]
                                                                  ["Material"]
                                                              .toString(),
                                                          style: GoogleFonts.lato(
                                                              textStyle: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .titleLarge,
                                                              color:
                                                                  ColorTheme
                                                                      .blue_2,
                                                              fontSize: 17,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              fontStyle:
                                                                  FontStyle
                                                                      .normal,
                                                              letterSpacing:
                                                                  0.2),
                                                        ),
                                                        SizedBox(
                                                          height: 8,
                                                        ),
                                                        Text(
                                                          item_2["GroupBatch"]
                                                              .toString(),
                                                          style: GoogleFonts.lato(
                                                              textStyle: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .titleLarge,
                                                              color:
                                                                  Colors
                                                                      .black54,
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              fontStyle:
                                                                  FontStyle
                                                                      .normal,
                                                              letterSpacing:
                                                                  0.2),
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        Text(
                                                          (int.parse(item_2[
                                                                          "TargetQty"]
                                                                      .toString()) -
                                                                  int.parse(item_2[
                                                                          "currentQty"]
                                                                      .toString()))
                                                              .toString(),
                                                          style: GoogleFonts.lato(
                                                              textStyle: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .titleLarge,
                                                              color:
                                                                  ColorTheme
                                                                      .blue_2,
                                                              fontSize: 17,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              fontStyle:
                                                                  FontStyle
                                                                      .normal,
                                                              letterSpacing:
                                                                  0.2),
                                                        ),
                                                        SizedBox(
                                                          width: 4,
                                                        ),
                                                        Text(
                                                          "PC",
                                                          style: GoogleFonts.lato(
                                                              textStyle: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .titleLarge,
                                                              color:
                                                                  ColorTheme
                                                                      .blue_2,
                                                              fontSize: 15.5,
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
                                                  ],
                                                ),
                                              ),
                                              ListView.builder(
                                                physics:
                                                    const BouncingScrollPhysics(),
                                                shrinkWrap: true,
                                                itemCount:
                                                    item_2["Items"].length,
                                                itemBuilder:
                                                    (context, index_4) {
                                                  Map<String, dynamic> item_4 =
                                                      item_2["Items"][index_4];
                                                  return ( int.parse(item_4["Qty"]
                                                      .toString()) - int.parse(item_4["qtyTray"]
                                                      .toString()) == 0) ? Container() : Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 12.0),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                          border: Border(
                                                              top: BorderSide(
                                                                  color: Colors
                                                                      .grey
                                                                      .shade200))),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                top: 8.0,
                                                                left: 12,
                                                                right: 12),
                                                        child: Row(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Container(
                                                                  decoration: BoxDecoration(
                                                                      color: Color(
                                                                          0xff79DAE8),
                                                                      borderRadius:
                                                                          BorderRadius.all(
                                                                              Radius.circular(4))),
                                                                  child:
                                                                      Padding(
                                                                    padding:
                                                                        const EdgeInsets.all(
                                                                            4.0),
                                                                    child:
                                                                        Center(
                                                                      child:
                                                                          Text(
                                                                        item_4["Locker"]
                                                                            .toString(),
                                                                        style: GoogleFonts.lato(
                                                                            textStyle: Theme.of(context)
                                                                                .textTheme
                                                                                .titleLarge,
                                                                            color: Colors
                                                                                .black87,
                                                                            fontSize:
                                                                                12,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                            fontStyle: FontStyle.normal,
                                                                            letterSpacing: 0.2),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                                SizedBox(width: 8,),
                                                                Text(
                                                                  item_4["Name_Out"]
                                                                      .toString().toUpperCase(),
                                                                  style: GoogleFonts.lato(
                                                                      textStyle: Theme.of(
                                                                          context)
                                                                          .textTheme
                                                                          .titleLarge,
                                                                      color: Colors
                                                                          .black54,
                                                                      fontSize: 12,
                                                                      fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                      fontStyle:
                                                                      FontStyle
                                                                          .normal,
                                                                      letterSpacing:
                                                                      0.2),
                                                                ),
                                                                // Padding(
                                                                //   padding: const EdgeInsets
                                                                //           .only(
                                                                //       left:
                                                                //           4.0),
                                                                //   child: Text(
                                                                //     DateFormat("EEE  MM/dd/yyyy  (HH:mm)").format(DateFormat(
                                                                //             "MM/dd/yyyy hh:mm:ss a")
                                                                //         .parse(item_4["Timestamp_Out_Time"]
                                                                //             .toString())),
                                                                //     style: GoogleFonts.lato(
                                                                //         textStyle: Theme.of(context)
                                                                //             .textTheme
                                                                //             .titleLarge,
                                                                //         color: Colors
                                                                //             .black54,
                                                                //         fontSize:
                                                                //             14,
                                                                //         fontWeight:
                                                                //             FontWeight
                                                                //                 .w400,
                                                                //         fontStyle:
                                                                //             FontStyle
                                                                //                 .normal,
                                                                //         letterSpacing:
                                                                //             0.2),
                                                                //   ),
                                                                // ),
                                                              ],
                                                            ),
                                                            Text(
                                                              ( int.parse(item_4["Qty"]
                                                                  .toString()) - int.parse(item_4["qtyTray"]
                                                                  .toString())).toString() + "  PC",
                                                              style: GoogleFonts.lato(
                                                                  textStyle: Theme.of(
                                                                          context)
                                                                      .textTheme
                                                                      .titleLarge,
                                                                  color: Colors
                                                                      .black54,
                                                                  fontSize: 12,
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
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
          ),
        ),
      ),
    );
  }

  Production_Content_2() {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(40),
          child: AppBar(
            centerTitle: true,
            automaticallyImplyLeading: false,
            backgroundColor: Color(0xff79DAE8),
            elevation: 0,
            flexibleSpace: Center(
              child: Row(
                children: [
                  Expanded(
                    flex: 12,
                    child: SizedBox(
                      height: 56,
                      child: Padding(
                        padding: const EdgeInsets.only(
                            bottom: 8, left: 16, right: 16),
                        child: FocusScope(
                          child: Focus(
                            onFocusChange: (focus) {
                              setState(() {
                                focused = !focused;
                              });
                              print("focus: $focused");
                            },
                            child: TextField(
                              autofocus: false,
                              focusNode: prodfocus,
                              //TODO - Node
                              maxLines: 1,
                              controller: ProdTextField,
                              //TODO - TextField Controller
                              textAlignVertical: TextAlignVertical.bottom,
                              obscureText: false,
                              style: TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14),
                              decoration: InputDecoration(
                                fillColor: Colors.white,
                                filled: true,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade200),
                                ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  size: 14,
                                ),
                                suffixIcon: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            ProdTextField.text =
                                                ""; //TODO - TextField Controller
                                            getProd("");
                                          });
                                        },
                                        child: Icon(
                                          Icons.clear_rounded,
                                          size: 14,
                                        ),
                                      ),
                                hintText: 'Search by tray or production order...',
                                hintStyle: GoogleFonts.lato(
                                    textStyle:
                                        Theme.of(context).textTheme.titleLarge,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w300,
                                    fontStyle: FontStyle.normal,
                                    letterSpacing: 0.4,
                                    color: Colors.black38),
                              ),
                              onChanged: (value) {
                                getProd(value);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        drawer: Drawer(
          elevation: 0,
          backgroundColor: Colors.grey[100],
          child: Column(
            children: [
              DrawerHeader(
                child: Image.asset(
                  'assets/Images/bac_logo.png',
                ),
              ),
              GestureDetector(
                onTap: () {
                  signOutDialog(context);
                },
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text(
                    "SIGNOUT",
                    style: GoogleFonts.lato(
                        textStyle: Theme.of(context).textTheme.titleLarge,
                        color: Colors.black54,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.normal,
                        letterSpacing: 4),
                  ),
                ),
              ),
            ],
          ),
        ),
        key: prodScaffoldKey,
        // floatingActionButton: FloatingActionButton(
        //   backgroundColor: Color(0xff79DAE8),
        //   onPressed: () {
        //     Navigator.pushReplacement(
        //       context,
        //       MaterialPageRoute(
        //         builder: (context) {
        //           return QR_Production(
        //             link_ID: widget.link_ID,
        //             link_Name: widget.link_Name,
        //             link_Level: widget.link_Level,
        //           );
        //         },
        //       ),
        //     );
        //   },
        //   child: Icon(
        //     Icons.qr_code_rounded,
        //     color: ColorTheme.bacColor,
        //   ),
        // ),
        body: LiquidPullToRefresh(
          animSpeedFactor: 2,
          backgroundColor: Colors.white,
          color: Color(0xff79DAE8),
          key: _refreshIndicatorKey,
          onRefresh: _handleRefreshProd,
          showChildOpacityTransition: true,
          child: Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: (prodList.length == 0)
                ? ListView.builder(
                    physics: AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics()),
                    shrinkWrap: true,
                    itemCount: 1, //TODO - List
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.65,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Center(
                                  child: Text(
                                    "Congratulations on a job well done!",
                                    style: GoogleFonts.lato(
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                        color: Colors.black38,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                        fontStyle: FontStyle.normal,
                                        letterSpacing: 0.2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Center(
                                  child: Lottie.network(
                                      'https://assets8.lottiefiles.com/packages/lf20_wjGXUyYZSf.json',
                                      frameRate: FrameRate.max,
                                      repeat: false),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    })
                : ListView.builder(
                    physics: AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics()),
                    shrinkWrap: true,
                    itemCount: prodList.length, //TODO - List
                    itemBuilder: (context, index) {
                      Map<String, dynamic> item = prodList[index]; //TODO - List

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                  bottom: 16.0, left: 24, right: 16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item["Group"].toString().toUpperCase(),
                                    style: GoogleFonts.lato(
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                        color: Colors.black38,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                        fontStyle: FontStyle.normal,
                                        letterSpacing: 0.2),
                                  ),
                                  // GestureDetector(
                                  //     onTap: () {
                                  //       print(item["Group"].toString());
                                  //       Navigator.pushReplacement(
                                  //         context,
                                  //         MaterialPageRoute(
                                  //           builder: (context) {
                                  //             return textOutTray(
                                  //               link_ID: widget.link_ID,
                                  //               link_Name: widget.link_Name,
                                  //               link_Level: widget.link_Level,
                                  //               Tray: item["Group"].toString(),
                                  //               userNameUpdate: '',
                                  //             );
                                  //           },
                                  //         ),
                                  //       );
                                  //       // updateProd(item["Group"].toString());
                                  //     },
                                  //     child: Icon(
                                  //       MdiIcons.cartOutline,
                                  //       size: 18,
                                  //     )),
                                ],
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                              ),
                              child: ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: item["GroupOrder"].length,
                                itemBuilder: (context, index_2) {
                                  Map<String, dynamic> item_2 =
                                  item["GroupOrder"][index_2];
                                  return GestureDetector(
                                    onTap: (){
                                      print(item_2["GroupOrder"].toString());
                                      print(item["Group"].toString());
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) {
                                            return textOutTray(
                                              link_ID: widget.link_ID,
                                              link_Name: widget.link_Name,
                                              link_Level: widget.link_Level,
                                              Tray: item["Group"].toString(),
                                              userNameUpdate: '', prodOrder: item_2["GroupOrder"].toString(),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            border: (index_2 == 0)
                                                ? null
                                                : Border(
                                                top: BorderSide(
                                                    color: Colors
                                                        .grey.shade200,
                                                    width: (itemVisibility[
                                                    index])
                                                        ? 2
                                                        : 1)),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                top: 12.0,
                                                bottom: 12.0,
                                                left: 24,
                                                right: 24),
                                            child: Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    // Icon(
                                                    //   (itemVisibility[index])
                                                    //       ? MdiIcons.menuUp
                                                    //       : MdiIcons.menuDown,
                                                    //   size: 18,
                                                    // ),
                                                    SizedBox(
                                                      width: 4,
                                                    ),
                                                    Text(
                                                      item_2["GroupOrder"]
                                                          .toString(),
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
                                                  ],
                                                ),
                                                Icon(
                                                  MdiIcons.cartOutline,
                                                  size: 18,
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                        (itemVisibility[index])
                                            ? Padding(
                                          padding: const EdgeInsets.only(
                                              left: 8,
                                              right: 12,
                                              bottom: 8),
                                          child: ListView.builder(
                                            physics:
                                            const BouncingScrollPhysics(),
                                            shrinkWrap: true,
                                            itemCount:
                                            item_2["GroupBatch"]
                                                .length,
                                            itemBuilder:
                                                (context, index_3) {
                                              Map<String, dynamic>
                                              item_3 =
                                              item_2["GroupBatch"]
                                              [index_3];
                                              // print("item_3 : " +
                                              //     item_3.toString());
                                              return Container(
                                                decoration: BoxDecoration(
                                                  // color: (index_3 % 2 == 0) ? Colors.white : Colors.grey.shade200,
                                                  color: Colors.white,

                                                  // color: (DateFormat("MM/dd/yyyy hh:mm:ss a")
                                                  //     .parse(item_3["Items"][0][
                                                  // "Timestamp_In_Time"]
                                                  //     .toString())
                                                  //     .isBefore(DateTime.now()) ==
                                                  //     true) ? Colors.red.shade200 : Colors.white,
                                                  // border: (item_2["GroupBatch"].length == index_3+1) ? null : Border(bottom: BorderSide(color: Colors.grey.shade200))
                                                ),
                                                child: Padding(
                                                  padding:
                                                  const EdgeInsets
                                                      .only(
                                                    top: 0.0,
                                                    bottom: 0.0,
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      Padding(
                                                        padding:
                                                        const EdgeInsets
                                                            .only(
                                                          left: 0,
                                                          right: 12,
                                                        ),
                                                        child: Row(
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .end,
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Icon(
                                                                  MdiIcons
                                                                      .menuDown,
                                                                  size:
                                                                  18,
                                                                  color: Colors
                                                                      .transparent,
                                                                ),
                                                                SizedBox(
                                                                  width:
                                                                  4,
                                                                ),
                                                              ],
                                                            ),
                                                            Expanded(
                                                              flex: 1,
                                                              child:
                                                              Container(
                                                                decoration:
                                                                BoxDecoration(
                                                                  border: (index_3 ==
                                                                      0)
                                                                      ? null
                                                                      : Border(
                                                                    top: BorderSide(color: Colors.grey.shade200),
                                                                  ),
                                                                ),
                                                                child:
                                                                Padding(
                                                                  padding:
                                                                  const EdgeInsets.only(
                                                                    top:
                                                                    12.0,
                                                                    bottom:
                                                                    12.0,
                                                                  ),
                                                                  child:
                                                                  Row(
                                                                    mainAxisAlignment:
                                                                    MainAxisAlignment.spaceBetween,
                                                                    children: [
                                                                      Row(
                                                                        children: [
                                                                          Text(
                                                                            item_3["Items"][0]["Material"].toString(),
                                                                            style: GoogleFonts.lato(textStyle: Theme.of(context).textTheme.titleLarge, color: ColorTheme.blue_2, fontSize: 14, fontWeight: FontWeight.w700, fontStyle: FontStyle.normal, letterSpacing: 0.2),
                                                                          ),
                                                                          SizedBox(
                                                                            width: 8,
                                                                          ),
                                                                          Container(
                                                                            decoration: BoxDecoration(
                                                                              // color: Color(0xff79DAE8),
                                                                                borderRadius: BorderRadius.all(Radius.circular(4)),
                                                                                border: Border.all(color: Colors.grey.shade200)),
                                                                            child: Row(
                                                                              crossAxisAlignment: CrossAxisAlignment.center,
                                                                              children: [
                                                                                Text(
                                                                                  "|",
                                                                                  style: GoogleFonts.lato(textStyle: Theme.of(context).textTheme.titleLarge, color: Colors.transparent, fontSize: 12.5, fontWeight: FontWeight.w700, fontStyle: FontStyle.normal, letterSpacing: 0.2),
                                                                                ),
                                                                                Text(
                                                                                  item_3["GroupBatch"].toString(),
                                                                                  style: GoogleFonts.lato(textStyle: Theme.of(context).textTheme.titleLarge, color: Colors.black54, fontSize: 12.5, fontWeight: FontWeight.w500, fontStyle: FontStyle.normal, letterSpacing: 0.2),
                                                                                ),
                                                                                Text(
                                                                                  "|",
                                                                                  style: GoogleFonts.lato(textStyle: Theme.of(context).textTheme.titleLarge, color: Colors.transparent, fontSize: 12, fontWeight: FontWeight.w700, fontStyle: FontStyle.normal, letterSpacing: 0.2),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      Row(
                                                                        mainAxisAlignment: MainAxisAlignment.end,
                                                                        crossAxisAlignment: CrossAxisAlignment.end,
                                                                        children: [
                                                                          Text(
                                                                            item_3["TotalQty"].toString(),
                                                                            style: GoogleFonts.lato(textStyle: Theme.of(context).textTheme.titleLarge, color: ColorTheme.blue_2, fontSize: 14, fontWeight: FontWeight.w700, fontStyle: FontStyle.normal, letterSpacing: 0.2),
                                                                          ),
                                                                          SizedBox(
                                                                            width: 4,
                                                                          ),
                                                                          Text(
                                                                            "PC",
                                                                            style: GoogleFonts.lato(textStyle: Theme.of(context).textTheme.titleLarge, color: ColorTheme.blue_2, fontSize: 14, fontWeight: FontWeight.w400, fontStyle: FontStyle.normal, letterSpacing: 0.2),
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
                                              );
                                            },
                                          ),
                                        )
                                            : Container()
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
          ),
        ),
      ),
    );
  }

  Future<void> signOutDialog(BuildContext context) {
    final textScale = (MediaQuery.of(context).textScaleFactor >= 1)
        ? 1 / MediaQuery.of(context).textScaleFactor
        : MediaQuery.of(context).textScaleFactor;
    return Dialogs.materialDialog(
      color: Colors.white,
      msg: 'Are you sure \nthat you want to sign out?',
      msgStyle: TextStyle(fontSize: textScale * 18),
      msgAlign: TextAlign.center,
      title: 'Sign Out',
      titleStyle: TextStyle(
          fontSize: textScale * 24,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade700),
      lottieBuilder: Lottie.network(
        'https://assets3.lottiefiles.com/packages/lf20_vmlm0zew.json',
        frameRate: FrameRate.max,
      ),
      dialogWidth: 0.3,
      context: context,
      actions: [
        OutlinedButton.icon(
          label: Text(
            'No',
            style: TextStyle(fontSize: textScale * 14),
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
            'Yes',
            style: TextStyle(fontSize: textScale * 14, color: Colors.black87),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.black87,
            backgroundColor: const Color(0xFF89f7fe),
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(18.0))),
            side: const BorderSide(color: Colors.black87, width: 1),
          ),
          onPressed: () {
            //TODO => go to login Screen
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return LoginScreen();
                },
              ),
            );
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

  Future<void> datePickerDialog(BuildContext context) {
    final textScale = (MediaQuery.of(context).textScaleFactor >= 1)
        ? 1 / MediaQuery.of(context).textScaleFactor
        : MediaQuery.of(context).textScaleFactor;
    return Dialogs.materialDialog(
        context: context,
        msg: 'Select date',
        msgStyle: GoogleFonts.lato(
            textStyle: Theme.of(context).textTheme.titleLarge,
            color: Color(0xff181441),
            fontSize: 16,
            fontWeight: FontWeight.w300,
            fontStyle: FontStyle.normal,
            letterSpacing: 0.4),
        actions: [
          Column(
            children: [
              SfDateRangePicker(
                onSelectionChanged: _onSelectionChanged,
                view: DateRangePickerView.month,
                monthViewSettings:
                    DateRangePickerMonthViewSettings(firstDayOfWeek: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 6,
                    child: OutlinedButton.icon(
                      label: Text(
                        'Clear',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade400,
                        backgroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.all(Radius.circular(18.0))),
                        side: BorderSide(color: Colors.grey.shade200, width: 1),
                      ),
                      onPressed: () async {
                        _selectedDate = "";
                       await getPlan(issueTextField.text, "");
                        Navigator.of(context).pop();
                      },
                      icon: Icon(
                        Icons.cancel_rounded,
                        size: 22,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(),
                  ),
                  Expanded(
                    flex:6,
                    child: OutlinedButton.icon(
                      label: Text(
                        'Confirm',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        backgroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(18.0))),
                        side: BorderSide(color: Colors.blue, width: 1),
                      ),
                      onPressed: () {
                        getPlan(issueTextField.text, _selectedDate);
                        Navigator.of(context).pop();
                      },
                      icon: Icon(
                        Icons.check_circle,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ]);
  }

  // Future<void> updateTrayDialog(BuildContext context, String Tray) {
  //   final textScale = (MediaQuery.of(context).textScaleFactor >= 1)
  //       ? 1 / MediaQuery.of(context).textScaleFactor
  //       : MediaQuery.of(context).textScaleFactor;
  //   return Dialogs.materialDialog(
  //     color: Colors.white,
  //     msg: 'Confirm Transportation',
  //     msgStyle: TextStyle(fontSize: textScale * 18),
  //     msgAlign: TextAlign.center,
  //     titleStyle: TextStyle(
  //         fontSize: textScale * 24,
  //         fontWeight: FontWeight.bold,
  //         color: Colors.blue.shade700),
  //     lottieBuilder: Lottie.network(
  //       'https://assets9.lottiefiles.com/packages/lf20_Tkwjw8.json',
  //       frameRate: FrameRate.max,
  //     ),
  //     dialogWidth: 0.3,
  //     context: context,
  //     actions: [
  //       OutlinedButton.icon(
  //         label: Text(
  //           'Cancel',
  //           style: TextStyle(fontSize: textScale * 14),
  //         ),
  //         style: OutlinedButton.styleFrom(
  //           foregroundColor: Colors.grey,
  //           backgroundColor: Colors.white,
  //           shape: const RoundedRectangleBorder(
  //               borderRadius: BorderRadius.all(Radius.circular(18.0))),
  //           side: BorderSide(color: Colors.grey.shade300, width: 1),
  //         ),
  //         onPressed: () {
  //           Navigator.of(context).pop();
  //         },
  //         icon: Icon(
  //           Icons.cancel_rounded,
  //           size: 22,
  //         ),
  //       ),
  //       OutlinedButton.icon(
  //         label: Text(
  //           'Confirm',
  //           style: TextStyle(fontSize: textScale * 14, color: Colors.black87),
  //         ),
  //         style: OutlinedButton.styleFrom(
  //           foregroundColor: Colors.black87,
  //           backgroundColor: const Color(0xFF89f7fe),
  //           shape: const RoundedRectangleBorder(
  //               borderRadius: BorderRadius.all(Radius.circular(18.0))),
  //           side: const BorderSide(color: Colors.black87, width: 1),
  //         ),
  //         onPressed: () async {
  //           Navigator.of(context).pop();
  //           await updateProd(Tray);
  //           await getProd(ProdTextField.text);
  //           setState(() {
  //             ProdTextField.text = "";
  //             ProdTextField.clear();
  //           });
  //         },
  //         icon: Icon(
  //           Icons.check_circle_rounded,
  //           color: Colors.black87,
  //           size: 22,
  //         ),
  //       ),
  //     ],
  //   );
  // }

  void _onSelectionChanged(DateRangePickerSelectionChangedArgs args) {
    setState(() {
      if (args.value is PickerDateRange) {
        _range = '${DateFormat('dd/MM/yyyy').format(args.value.startDate)} -'
            // ignore: lines_longer_than_80_chars
            ' ${DateFormat('dd/MM/yyyy').format(args.value.endDate ?? args.value.startDate)}';
      } else if (args.value is DateTime) {
        _selectedDate = args.value.toString();
      } else if (args.value is List<DateTime>) {
        _dateCount = args.value.length.toString();
      } else {
        _rangeCount = args.value.length.toString();
      }
      print("_range : " + _range.toString());
      print("_selectedDate : " + _selectedDate.toString());
      print("_dateCount : " + _dateCount.toString());
      print("_rangeCount : " + _rangeCount.toString());
    });
  }

  //TODO - block back
  Future<bool> _onWillPop() async {
    return false; //<-- SEE HERE
  }
}
