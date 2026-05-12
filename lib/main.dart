import 'package:flutter/material.dart';
import 'package:sema_link/pages/screens/chats_page.dart';
import 'package:sema_link/pages/screens/select_contact_page.dart';
import 'package:sema_link/pages/screens/single_chat_page.dart';
import 'package:sizer/sizer.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Flutter Demo',
          home: ChatsPage(),
        );
      }
    );
  }
}
