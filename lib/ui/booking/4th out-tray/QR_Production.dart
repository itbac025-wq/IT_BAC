import 'dart:developer';
import 'dart:io';

import 'package:dry_material/ui/mainboard.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

class QR_Production extends StatefulWidget {
  const QR_Production({Key? key, required this.link_ID, required this.link_Name, required this.link_Level}) : super(key: key);

  final String link_ID;
  final String link_Name;
  final String link_Level;

  @override
  State<QR_Production> createState() => _QR_ProductionState();
}

class _QR_ProductionState extends State<QR_Production> {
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
            MainBoard(
           link_ID: widget.link_ID, link_Name: widget.link_Name, link_Level: widget.link_Level, tabNumber: 3, prodSearch: empNumber,
            ),
            inheritTheme: true,
            ctx: context),
      );
    }
  }
}
