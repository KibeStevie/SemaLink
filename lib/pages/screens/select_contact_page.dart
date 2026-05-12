import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:sema_link/core/services/dummy_data_service.dart';
import 'package:sema_link/pages/screens/single_chat_page.dart';
import 'package:path/path.dart' as app_chat;
import 'package:permission_handler/permission_handler.dart' hide PermissionStatus;

class SelectContactPage extends StatefulWidget {
  final bool isForwarding;
  final String? forwardMessage;
  const SelectContactPage({super.key, this.isForwarding = false, this.forwardMessage});

  @override
  State<SelectContactPage> createState() => _SelectContactPageState();
}

class _SelectContactPageState extends State<SelectContactPage> {
  final TextEditingController _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  List<Contact> _allContacts = [];
  List<Contact> _filteredContacts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initContacts();
    _phoneController.addListener(_onSearchChanged);
  }

  Future<void> _initContacts() async {
    // Request permission first - request() returns PermissionStatus, not bool
    final status = await FlutterContacts.permissions.request(PermissionType.readWrite);

    if (status == PermissionStatus.granted) {
      try {
        final contacts = await FlutterContacts.getAll(properties: {ContactProperty.photoThumbnail, ContactProperty.phone, ContactProperty.name});
        setState(() {
          _allContacts = contacts;
          _filteredContacts = contacts;
          _isLoading = false;
        });
      } catch (e) {
        setState(() => _isLoading = false);
        // Show error message to user
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to load contacts')),
          );
        }
      }
    } else {
      setState(() => _isLoading = false);
      // Show permission denied message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contacts permission denied')),
        );
      }
    }
  }

  void _onSearchChanged() {
    final query = _phoneController.text.toLowerCase();
    final normalizedQuery = app_chat.normalize(query);

    setState(() {
      _filteredContacts = _allContacts.where((contact) {
        final name = contact.displayName?.toLowerCase() ?? '';
        final matchedPhone = contact.phones.any((p) {
          final normalizedPhone = app_chat.normalize(p.number);
          return normalizedPhone.contains(normalizedQuery);
        });

        return name.contains(query) || matchedPhone;
      }).toList();
    });
  }

  void _navigateToChat(String phoneNumber, {String? displayName}) {
    final threadId = _generateThreadId(phoneNumber);
    final normalizedAddress = _normalizePhoneNumber(phoneNumber);
    final addressToShow = displayName ?? phoneNumber;

    // This will either get existing chat or create a new one
    final chat = DummyDataService.getOrCreateChat(
        addressToShow,  // Store the display name or phone number as the address
        normalizedAddress,
        threadId
    );

    if (widget.isForwarding) {
      Navigator.pop(context, {
        'address': addressToShow,
        'threadId': chat.threadId,
        'message': widget.forwardMessage,
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SingleChatPage(
            threadId: chat.threadId,
            address: addressToShow,  // This will show in the AppBar
            normalizedAddress: phoneNumber,
            initialMessage: null,
          ),
        ),
      );
    }
  }

  String _generateThreadId(String address) {
    // Generate a unique thread ID based on the address
    // In a real app, you'd get this from your database
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  String _normalizePhoneNumber(String phone) {
    // Remove all non-digit characters
    return phone.replaceAll(RegExp(r'[^0-9+]'), '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _phoneController.text.trim();
    final isNumber = RegExp(r'^[0-9+\-() ]+$').hasMatch(query);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isForwarding ? 'Forward Message' : 'New Message'),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextFormField(
                  controller: _phoneController,
                  style: theme.textTheme.bodyLarge,
                  decoration: InputDecoration(
                      labelText: 'To',
                      hintText: 'Name or phone number',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHigh
                  ),
                  autofocus: true,
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  query.isEmpty ? 'Contacts' : 'Suggestions',
                  style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    if (query.isNotEmpty && isNumber)
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primary,
                          child: Icon(Icons.send, color: theme.colorScheme.onPrimary, size: 20),
                        ),
                        title: Text('Message $query'),
                        subtitle: const Text("New number"),
                        onTap: () => _navigateToChat(query),
                      ),
                    ..._filteredContacts.map((contact) {
                      final phone = contact.phones.isNotEmpty ? contact.phones.first.number : '';
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: contact.photo?.thumbnail != null
                              ? MemoryImage(contact.photo!.thumbnail!)
                              : null,
                          child: contact.photo?.thumbnail == null
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        title: Text(contact.displayName ?? 'Unknown'),
                        subtitle: Text(phone),
                        onTap: () => _navigateToChat(phone, displayName: contact.displayName),
                      );
                    }),
                    if (_filteredContacts.isEmpty && (!isNumber || query.isEmpty))
                      Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.person_search_outlined, size: 48, color: theme.colorScheme.outline),
                              const SizedBox(height: 16),
                              Text("No contacts found", style: theme.textTheme.bodyLarge),
                            ],
                          ),
                        ),
                      )
                  ],
                ),
              )
            ],
          )
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }
}