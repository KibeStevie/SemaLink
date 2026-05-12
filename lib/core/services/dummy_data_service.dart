// lib/services/dummy_data_service.dart
import 'dart:async';
import 'package:sema_link/models/app_chat.dart';
import 'package:sema_link/models/app_message.dart';

class DummyDataService {
  // Singleton pattern
  static final DummyDataService _instance = DummyDataService._internal();
  factory DummyDataService() => _instance;
  DummyDataService._internal();

  // Static list to maintain state across the app
  static List<AppChat> _chats = [];

  /// Initialize or reset the chats list
  static void initializeChats() {
    final now = DateTime.now();
    _chats = [
      AppChat(
        threadId: "1",
        address: "John Doe",
        normalizedAddress: "+254712345678",
        lastMessage: "Hey, are we meeting today?",
        lastMessageDate: now.subtract(const Duration(minutes: 5)),
        unreadCount: 3,
        recentMessages: [
          "Hey",
          "Are you available?",
          "Hey, are we meeting today?"
        ],
      ),
      AppChat(
        threadId: "2",
        address: "Mama",
        normalizedAddress: "+254700111222",
        lastMessage: "Usisahau kuleta mkate 🍞",
        lastMessageDate: now.subtract(const Duration(hours: 1)),
        unreadCount: 1,
        isPinned: true,
        recentMessages: [
          "Uko wapi?",
          "Usisahau kuleta mkate 🍞"
        ],
      ),
      AppChat(
        threadId: "3",
        address: "Work Group",
        normalizedAddress: "work_group_001",
        lastMessage: "Meeting moved to 2 PM.",
        lastMessageDate: now.subtract(const Duration(hours: 3)),
        unreadCount: 0,
        recentMessages: [
          "Morning team",
          "Meeting moved to 2 PM."
        ],
      ),
      AppChat(
        threadId: "4",
        address: "Sarah",
        normalizedAddress: "+254733445566",
        lastMessage: "See you soon ❤️",
        lastMessageDate: now.subtract(const Duration(days: 1)),
        unreadCount: 0,
        recentMessages: [
          "How was your day?",
          "See you soon ❤️"
        ],
      ),
      AppChat(
        threadId: "5",
        address: "Delivery Guy",
        normalizedAddress: "+254799887766",
        lastMessage: "Your package has arrived.",
        lastMessageDate: now.subtract(const Duration(minutes: 30)),
        unreadCount: 2,
        recentMessages: [
          "On my way",
          "Your package has arrived."
        ],
      ),
      AppChat(
        threadId: "6",
        address: "Archived Chat",
        normalizedAddress: "+254711223344",
        lastMessage: "Old conversation",
        lastMessageDate: now.subtract(const Duration(days: 7)),
        unreadCount: 0,
        isArchived: true,
        recentMessages: [
          "Hello",
          "Old conversation"
        ],
      ),
      AppChat(
        threadId: "7",
        address: "No Messages Yet",
        normalizedAddress: "+254755000111",
        lastMessage: null,
        lastMessageDate: null,
        unreadCount: 0,
        recentMessages: [],
      ),
    ];
  }

  /// Get all chats (returns current state)
  static List<AppChat> getChats() {
    if (_chats.isEmpty) {
      initializeChats();
    }
    return _chats;
  }

  /// Get a specific chat by threadId
  static AppChat? getChatById(String threadId) {
    try {
      return _chats.firstWhere((chat) => chat.threadId == threadId);
    } catch (e) {
      return null;
    }
  }

  /// Get or create a chat by address
  static AppChat getOrCreateChat(String address, String normalizedAddress, String threadId) {
    try {
      // Try to find existing chat by address or normalizedAddress
      final existingChat = _chats.firstWhere(
            (chat) => chat.address == address || chat.normalizedAddress == normalizedAddress,
      );
      return existingChat;
    } catch (e) {
      // Chat doesn't exist, create new one
      return createNewChat(address, normalizedAddress, threadId);
    }
  }

  /// Create a new chat
  static AppChat createNewChat(String address, String normalizedAddress, String threadId) {
    final newChat = AppChat(
      threadId: threadId,
      address: address,
      normalizedAddress: normalizedAddress,
      lastMessage: null,
      lastMessageDate: null,
      unreadCount: 0,
      isPinned: false,
      isArchived: false,
      recentMessages: [],
    );

    // Insert at the beginning of the list
    _chats.insert(0, newChat);
    return newChat;
  }

  /// Update existing chat with new message
  static void updateChatWithMessage(String threadId, String message, DateTime messageDate, bool isOutgoing) {
    final chatIndex = _chats.indexWhere((chat) => chat.threadId == threadId);

    if (chatIndex != -1) {
      final oldChat = _chats[chatIndex];
      final updatedChat = AppChat(
        threadId: oldChat.threadId,
        address: oldChat.address,
        normalizedAddress: oldChat.normalizedAddress,
        lastMessage: message,
        lastMessageDate: messageDate,
        unreadCount: isOutgoing ? oldChat.unreadCount : oldChat.unreadCount + 1,
        isPinned: oldChat.isPinned,
        isArchived: oldChat.isArchived,
        recentMessages: [message, ...oldChat.recentMessages.take(4)], // Keep last 5 messages
      );

      // Move chat to top if it's not already
      _chats.removeAt(chatIndex);
      _chats.insert(0, updatedChat);
    }
  }

  /// Delete a chat
  static void deleteChat(String threadId) {
    _chats.removeWhere((chat) => chat.threadId == threadId);
  }

  /// Archive a chat
  static void archiveChat(String threadId) {
    final chatIndex = _chats.indexWhere((chat) => chat.threadId == threadId);
    if (chatIndex != -1) {
      final oldChat = _chats[chatIndex];
      final updatedChat = AppChat(
        threadId: oldChat.threadId,
        address: oldChat.address,
        normalizedAddress: oldChat.normalizedAddress,
        lastMessage: oldChat.lastMessage,
        lastMessageDate: oldChat.lastMessageDate,
        unreadCount: oldChat.unreadCount,
        isPinned: oldChat.isPinned,
        isArchived: true,
        recentMessages: oldChat.recentMessages,
      );
      _chats[chatIndex] = updatedChat;
    }
  }

  /// Pin or unpin a chat
  static void togglePinChat(String threadId) {
    final chatIndex = _chats.indexWhere((chat) => chat.threadId == threadId);
    if (chatIndex != -1) {
      final oldChat = _chats[chatIndex];
      final updatedChat = AppChat(
        threadId: oldChat.threadId,
        address: oldChat.address,
        normalizedAddress: oldChat.normalizedAddress,
        lastMessage: oldChat.lastMessage,
        lastMessageDate: oldChat.lastMessageDate,
        unreadCount: oldChat.unreadCount,
        isPinned: !oldChat.isPinned,
        isArchived: oldChat.isArchived,
        recentMessages: oldChat.recentMessages,
      );
      _chats[chatIndex] = updatedChat;

      // Reorder: Move pinned chats to top
      _chats.sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        return 0;
      });
    }
  }

  /// Generate dummy messages for a specific threadId
  static Future<List<AppMessage>> getMessagesForThread(String threadId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    final now = DateTime.now().millisecondsSinceEpoch;

    // Pre-defined message sets per thread for consistency
    final Map<String, List<AppMessage>> threadMessages = {
      "1": [
        AppMessage(
          id: 101, address: "+254712345678", body: "Hey!",
          date: now - 7200000, type: 1, threadId: "1",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
        AppMessage(
          id: 102, address: "+254712345678", body: "Are you available?",
          date: now - 7100000, type: 1, threadId: "1",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
        AppMessage(
          id: 103, address: "+254712345678", body: "Hey, are we meeting today?",
          date: now - 300000, type: 1, threadId: "1",
          status: MessageStatus.delivered, read: false, simId: 1,
        ),
      ],
      "2": [
        AppMessage(
          id: 201, address: "+254700111222", body: "Uko wapi?",
          date: now - 7200000, type: 1, threadId: "2",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
        AppMessage(
          id: 202, address: "+254700111222", body: "Niko poa, na wewe?",
          date: now - 7100000, type: 2, threadId: "2",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
        AppMessage(
          id: 203, address: "+254700111222", body: "Usisahau kuleta mkate 🍞",
          date: now - 3600000, type: 1, threadId: "2",
          status: MessageStatus.delivered, read: false, simId: 1,
        ),
      ],
      "3": [
        AppMessage(
          id: 301, address: "work_group_001", body: "Morning team",
          date: now - 14400000, type: 1, threadId: "3",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
        AppMessage(
          id: 302, address: "work_group_001", body: "Meeting moved to 2 PM.",
          date: now - 10800000, type: 1, threadId: "3",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
      ],
      "4": [
        AppMessage(
          id: 401, address: "+254733445566", body: "How was your day?",
          date: now - 172800000, type: 2, threadId: "4",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
        AppMessage(
          id: 402, address: "+254733445566", body: "It was great! Thanks for asking 😊",
          date: now - 172700000, type: 1, threadId: "4",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
        AppMessage(
          id: 403, address: "+254733445566", body: "See you soon ❤️",
          date: now - 86400000, type: 1, threadId: "4",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
      ],
      "5": [
        AppMessage(
          id: 501, address: "+254799887766", body: "Hi, your order #12345 is out for delivery",
          date: now - 3600000, type: 1, threadId: "5",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
        AppMessage(
          id: 502, address: "+254799887766", body: "On my way",
          date: now - 2100000, type: 1, threadId: "5",
          status: MessageStatus.delivered, read: true, simId: 1,
        ),
        AppMessage(
          id: 503, address: "+254799887766", body: "Your package has arrived.",
          date: now - 1800000, type: 1, threadId: "5",
          status: MessageStatus.delivered, read: false, simId: 1,
        ),
      ],
    };

    // Return messages for thread or empty list for new chats
    if (threadMessages.containsKey(threadId)) {
      return threadMessages[threadId]!;
    } else if (threadId == "default") {
      return threadMessages["default"]!;
    } else {
      // Return empty list for new chats
      return [];
    }
  }

  // Default messages for fallback
  static final defaultMessages = [
    AppMessage(
      id: 901, address: "unknown", body: "Hello! 👋",
      date: DateTime.now().millisecondsSinceEpoch - 7200000, type: 1, threadId: "default",
      status: MessageStatus.delivered, read: true, simId: 1,
    ),
    AppMessage(
      id: 902, address: "unknown", body: "Hi there! How can I help you?",
      date: DateTime.now().millisecondsSinceEpoch - 7100000, type: 2, threadId: "default",
      status: MessageStatus.delivered, read: true, simId: 1,
    ),
  ];

  /// Simulate sending a new message (adds to local state only)
  static AppMessage createOutgoingMessage({
    required String threadId,
    required String address,
    required String body,
    required int simId,
  }) {
    // Ensure address is never empty
    final safeAddress = address.isEmpty ? "Unknown" : address;
    final messageDate = DateTime.now();

    // Update chat with this new message
    updateChatWithMessage(threadId, body, messageDate, true);

    return AppMessage(
      id: DateTime.now().millisecondsSinceEpoch,
      address: safeAddress,
      body: body,
      date: messageDate.millisecondsSinceEpoch,
      type: 2, // outgoing
      threadId: threadId,
      status: MessageStatus.sent,
      read: true,
      simId: simId,
    );
  }

  static AppMessage createIncomingMessage({
    required String threadId,
    required String address,
    required String body,
    required int simId,
  }) {
    // Ensure address is never empty
    final safeAddress = address.isEmpty ? "Unknown" : address;
    final messageDate = DateTime.now();

    // Update chat with this new message
    updateChatWithMessage(threadId, body, messageDate, false);

    return AppMessage(
      id: DateTime.now().millisecondsSinceEpoch,
      address: safeAddress,
      body: body,
      date: messageDate.millisecondsSinceEpoch,
      type: 1, // incoming
      threadId: threadId,
      status: MessageStatus.delivered,
      read: false,
      simId: simId,
    );
  }

  /// Clear all chats (useful for testing)
  static void clearAllChats() {
    _chats.clear();
  }

  /// Reset to initial state (useful for testing)
  static void resetToInitialState() {
    clearAllChats();
    initializeChats();
  }
}