
import 'package:dry_material/ui/booking/1st%20in-oven/Booking_Oven.dart';
import 'package:dry_material/ui/Login/Login_Screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BAC Dry Material',
      theme: ThemeData(
        //TODO - Font
        textTheme: GoogleFonts.latoTextTheme(
          Theme.of(context).textTheme,
        ),
        //TODO - Font
        primaryTextTheme: GoogleFonts.latoTextTheme(
          Theme.of(context).primaryTextTheme,
        ),
        primarySwatch: Colors.blue,
      ),
      home: const LoginScreen(),
    );
  }
}