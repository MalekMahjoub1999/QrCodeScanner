import 'package:flutter/material.dart';
import 'package:grcodeouma/qrcode.dart';



void main()=>runApp(MaterialApp(
  initialRoute: '/',
  routes: {
    '/':(context)=>QrCodeScreen(),
  },
));