
import 'package:flutter/material.dart'; 
import 'package:flyweis_agora_app/feature/call_service/presentation/pages/call_page.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

void main() {
  runApp(  const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const GetMaterialApp(
       debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child:CallPage(),
        ),
      ),
    );
  }
}