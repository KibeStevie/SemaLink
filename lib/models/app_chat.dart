import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppChat {
  final String threadId;
  final String address;
  final String normalizedAddress;
  final String? lastMessage;
  final DateTime? lastMessageDate;
  final int unreadCount;
  final bool isPinned;
  final bool isArchived;
  final List<String> recentMessages;

  AppChat({
    required this.threadId,
    required this.address,
    required this.normalizedAddress,
    this.lastMessage,
    this.lastMessageDate,
    this.unreadCount = 0,
    this.isPinned = false,
    this.isArchived = false,
    this.recentMessages = const []
  });




  Widget prefix(Color color) {
    // if (AppChat) {
    //
    // }

    if (address.startsWith(RegExp(r'[a-zA-Z]')) && address.isNotEmpty) {
      return Text(address[0].toUpperCase(),
          style: TextStyle(color: color, fontWeight: FontWeight.bold));
    }
    return Icon(Icons.person_outline, color: color,);
  }
}