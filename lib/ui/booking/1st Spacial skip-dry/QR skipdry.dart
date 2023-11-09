import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:dry_material/ui/booking/1st%20Spacial%20skip-dry/skipDry.dart';
import 'package:dry_material/ui/booking/1st%20in-oven/Booking_Oven.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:page_transition/page_transition.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:vibration/vibration.dart';
class QRskipdry extends StatefulWidget {
  const QRskipdry({Key? key, required this.link_ID, required this.link_Name, required this.link_Level, required this.order, required this.part}) : super(key: key);

  final String link_ID;
  final String link_Name;
  final String link_Level;

  final String order;
  final String part;

  @override
  State<QRskipdry> createState() => _QRskipdryState();
}

class _QRskipdryState extends State<QRskipdry> {
  //TODO - GlobalKey variable
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');

  //TODO - Qr Scanner variable
  late Barcode? result;
  late QRViewController controller;

  //TODO - ordinary variable
  late String empNumber;
  @override
  void initState() {
    super.initState();

    print("Scan Skip Dry **********");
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
      // await apiLogin();
      controller.pauseCamera();
      controller.stopCamera();
      Navigator.push(
        context,
        PageTransition(
            type:
            PageTransitionType
                .bottomToTop,
            child:
            SkipDry(
              scanOven: empNumber, order: widget.order, link_ID: widget.link_ID, link_Name: widget.link_Name, link_Level: widget.link_Level, currentPage: '0', part: widget.part,
            ),
            inheritTheme: true,
            ctx: context),
      );
    }
  }

}
