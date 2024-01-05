import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dry_material/ui/booking/4th%20out-tray/update_OutTray.dart';
import 'package:dry_material/ui/mainboard.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:dry_material/tool/api.dart';

class QR_OutOutTray extends StatefulWidget {
  const QR_OutOutTray({Key? key, required this.link_ID, required this.link_Name, required this.link_Level, required this.Tray}) : super(key: key);

  final String link_ID;
  final String link_Name;
  final String link_Level;

  final String Tray;

  @override
  State<QR_OutOutTray> createState() => _QR_OutOutTrayState();
}

class _QR_OutOutTrayState extends State<QR_OutOutTray> {
  //TODO - GlobalKey variable
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');

  //TODO - Qr Scanner variable
  late Barcode? result;
  late QRViewController controller;

  //TODO - ordinary variable
  late String empNumber;

  late Timer _timer;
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
    print("result : " + result!.code.toString());
    if (result != null) {
      setState(() {
        empNumber = result!.code.toString().split('|')[0].trim();
        print("empNumber : " + empNumber);
      });
      // await apiLogin();
      controller.pauseCamera();
      controller.stopCamera();
      await checkUser(empNumber);
      // await updateTrayDialog(context,empNumber );
    }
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
          fontSize: textScale * 24,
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
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return textOutTray(
                    link_ID: widget.link_ID,
                    link_Name: widget.link_Name,
                    link_Level: widget.link_Level,
                    Tray:widget.Tray,
                    userNameUpdate: '', prodOrder: '',
                  );
                },
              ),
            );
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
            size: 20,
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

      if(res.toString() == "1"){
        await updateTrayDialog(context,empNumber );
      }else{
        dryerDialog(context);

      }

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
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return textOutTray(
                    link_ID: widget.link_ID,
                    link_Name: widget.link_Name,
                    link_Level: widget.link_Level, Tray: widget.Tray, userNameUpdate: '', prodOrder: '',
                  );
                },
              ),
            );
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

  Future<void> updateProd(String Trayy, String userName) async {
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({
        "Tray": widget.Tray.trim(),
        "Username_Out": userName.trim().toUpperCase(),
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
              link_Level: widget.link_Level, tabNumber: 3, prodSearch: '',
            );
          },
        ),
      );
    } on DioError catch (e) {
      print(e);
    }
  }


}
