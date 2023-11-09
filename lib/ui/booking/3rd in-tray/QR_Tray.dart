import 'dart:developer';
import 'dart:io';

import 'package:dry_material/ui/booking/3rd%20in-tray/booking_Tray.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

class QR_Tray extends StatefulWidget {
  const QR_Tray({Key? key, required this.link_ID, required this.link_Name, required this.link_Level, required this.batch, required this.oven, required this.order}) : super(key: key);

  final String link_ID;
  final String link_Name;
  final String link_Level;

  final String batch;
  final String oven;
  final String order;

  @override
  State<QR_Tray> createState() => _QR_TrayState();
}

class _QR_TrayState extends State<QR_Tray> {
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
      Navigator.push(
        context,
        PageTransition(
            type:
            PageTransitionType
                .bottomToTop,
            child:
            InTray(
              scanTray: empNumber, order: widget.order, link_ID: widget.link_ID, link_Name: widget.link_Name, link_Level: widget.link_Level, batch: widget.batch, oven: widget.oven,
            ),
            inheritTheme: true,
            ctx: context),
      );
    }
  }
}
