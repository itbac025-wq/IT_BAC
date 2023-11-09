import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dry_material/ui/Login/Login_Screen.dart';
import 'package:dry_material/ui/mainboard.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:vibration/vibration.dart';
import 'package:dry_material/tool/api.dart';

class QrLogin extends StatefulWidget {
  const QrLogin({Key? key}) : super(key: key);

  @override
  State<QrLogin> createState() => _QrLoginState();
}

class _QrLoginState extends State<QrLogin> {

  //TODO - GlobalKey variable
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');

  //TODO - Qr Scanner variable
  late Barcode? result;
  late QRViewController controller;

  //TODO - ordinary variable
  late String empNumber;
  bool Login = false;
  var realname;

  @override
  void initState() {
    super.initState();
  }

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller.pauseCamera();
    }
    controller.resumeCamera();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Content();
  }

  Widget Content() {
    return SafeArea(
      child: Scaffold(
        body: Column(
          children: <Widget>[
            Expanded(flex: 4, child: _buildQrView(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildQrView(BuildContext context) {
    var scanArea = (MediaQuery
        .of(context)
        .size
        .width < 400 || MediaQuery
        .of(context)
        .size
        .height < 400)
        ? MediaQuery
        .of(context)
        .size
        .height * 0.4
        : MediaQuery
        .of(context)
        .size
        .height * 0.4;
    return QRView(
      key: qrKey,
      onQRViewCreated: _onQRViewCreated,
      overlay: QrScannerOverlayShape(
          borderColor: Colors.red,
          borderRadius: 10,
          borderLength: 30,
          borderWidth: 10,
          cutOutSize: scanArea),
      onPermissionSet: (ctrl, p) => _onPermissionSet(context, ctrl, p),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    setState(() {
      this.controller = controller;
    });
    controller.scannedDataStream.listen((scanData) {
      setState(() {
        result = scanData;
        splitQR();
      });
    });
  }

  void _onPermissionSet(BuildContext context, QRViewController ctrl, bool p) {
    log('${DateTime.now().toIso8601String()}_onPermissionSet $p');
    if (!p) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('no Permission')),
      );
    }
  }

  splitQR() async {
    if (result != null) {
      setState(() {
        empNumber = result!.code.toString().split('|')[0].trim();
        print("empNumber : " + empNumber);
      });
      await checkLogin(empNumber);

    }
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
        controller.pauseCamera();
        controller.stopCamera();
        await getUname(username);
      } else {
        await showToast("Access Denied");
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
              link_ID: username,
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



  showToast(String toastMassage) {
    controller.pauseCamera();
    Vibration.vibrate(duration: 500);
    Fluttertoast.showToast(
        msg: toastMassage,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 14.0);
    Timer(const Duration(seconds: 1), () {
      controller.resumeCamera();
    });

    controller.stopCamera();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) {
          return LoginScreen();
        },
      ),
    );
  }
}
