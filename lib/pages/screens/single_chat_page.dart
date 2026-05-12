// lib/pages/screens/single_chat_page.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:sema_link/core/services/dummy_data_service.dart';
import 'package:sema_link/models/app_message.dart';
import 'package:sema_link/pages/widgets/chat/message_bubble.dart';

class SingleChatPage extends StatefulWidget {
  final String threadId;
  final String address;
  final String? normalizedAddress;
  final String? initialMessage;
  final AppMessage? searchedMessage;

  const SingleChatPage({
    super.key,
    required this.threadId,
    required this.address,
    this.normalizedAddress,
    this.initialMessage,
    this.searchedMessage,
  });

  @override
  State<SingleChatPage> createState() => _SingleChatPageState();
}

class _SingleChatPageState extends State<SingleChatPage> {
  final TextEditingController _textController = TextEditingController();
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();
  final Set<AppMessage> _selectedMessages = {};

  // State
  List<AppMessage> _messages = [];
  bool _isLoading = true;
  int _simId = 1; // Default SIM slot

  bool get _isSelectionMode => _selectedMessages.isNotEmpty;
  double _baseScale = 1.0;
  double _currentScale = 1.1;
  final double _minScale = 0.8;
  final double _maxScale = 2;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);
    try {
      _messages = await DummyDataService.getMessagesForThread(widget.threadId);

      // Add initial message if provided (for forwarding)
      if (widget.initialMessage != null && widget.initialMessage!.isNotEmpty) {
        final newMessage = DummyDataService.createOutgoingMessage(
          threadId: widget.threadId,
          address: widget.address,
          body: widget.initialMessage!,
          simId: _simId,
        );
        _messages.add(newMessage);

        // Update the chat with this message (moved to service)
        // The service already updates the chat in createOutgoingMessage
      }
    } catch (e) {
      print('Error loading messages: $e');
      _messages = [];
    } finally {
      setState(() => _isLoading = false);
      // Scroll to bottom after load
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_messages.isNotEmpty && _itemScrollController.isAttached) {
          _itemScrollController.jumpTo(index: _messages.length - 1);
        }
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _toggleSelection(AppMessage message) {
    setState(() {
      if (_selectedMessages.contains(message)) {
        _selectedMessages.remove(message);
      } else {
        _selectedMessages.add(message);
      }
    });
  }

  void _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    // Clear input immediately for better UX
    _textController.clear();

    // Create and add outgoing message
    final newMessage = DummyDataService.createOutgoingMessage(
      threadId: widget.threadId,
      address: widget.address,
      body: text,
      simId: _simId,
    );

    setState(() {
      _messages.add(newMessage);
    });

    // Scroll to new message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_itemScrollController.isAttached) {
        _itemScrollController.scrollTo(
          index: _messages.length - 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    // TODO: Replace with actual send API call
    print('Sending: $text to ${widget.address}');

    // Simulate reply after delay (for demo purposes)
    _simulateReply(text);
  }

  // Optional: Simulate a reply for demo purposes
  // In single_chat_page.dart, update the _simulateReply method
  void _simulateReply(String sentMessage) async {
    await Future.delayed(const Duration(seconds: 2));

    final replyMessage = DummyDataService.createIncomingMessage(
      threadId: widget.threadId,
      address: widget.address, // Make sure this is never empty
      body: "Thanks for your message: \"$sentMessage\"",
      simId: _simId,
    );

    if (mounted) {
      setState(() {
        _messages.add(replyMessage);
      });

      // Scroll to new reply
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_itemScrollController.isAttached) {
          _itemScrollController.scrollTo(
            index: _messages.length - 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // System UI overlay for transparent nav bar
    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: theme.brightness == Brightness.dark
          ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: theme.brightness == Brightness.dark
          ? Brightness.light : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        extendBody: true,
        backgroundColor: theme.colorScheme.surface,
        appBar: _buildAppBar(theme),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Stack(
          children: [
            GestureDetector(
              onScaleStart: (_) => _baseScale = _currentScale,
              onScaleUpdate: (details) {
                setState(() {
                  _currentScale = (_baseScale * details.scale)
                      .clamp(_minScale, _maxScale);
                });
              },
              child: Column(
                children: [
                  // Message list
                  Expanded(
                    child: _messages.isEmpty
                        ? _buildEmptyState(theme)
                        : ScrollablePositionedList.builder(
                      itemCount: _messages.length,
                      itemScrollController: _itemScrollController,
                      itemPositionsListener: _itemPositionsListener,
                      itemBuilder: (context, index) {
                        final message = _messages[index];
                        final isOutgoing = message.isOutgoing;
                        // FIX: Check if index > 0 before accessing index - 1
                        final showDateSeparator = index == 0 ||
                            (index > 0 &&
                                _messages[index - 1].date < message.date - 3600000);
                        final selected = _selectedMessages.contains(message);
                        final isHighlighted =
                            widget.searchedMessage?.id == message.id;

                        return GestureDetector(
                          onLongPress: () => _toggleSelection(message),
                          onTap: () {
                            if (_isSelectionMode) {
                              _toggleSelection(message);
                            }
                          },
                          child: MessageBubble(
                            message: message,
                            isOutgoing: isOutgoing,
                            showDateSeparator: showDateSeparator,
                            hide: false,
                            selected: selected,
                            isHighlighted: isHighlighted,
                            currentScale: _currentScale,
                          ),
                        );
                      },
                    ),
                  ),

                  // Input area with SafeArea for nav bar
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 48,
                                height: 48,
                                child: IconButton(
                                  icon: const Icon(Icons.sim_card_outlined),
                                  onPressed: () => _showSimSelector(),
                                  tooltip: 'SIM Slot',
                                ),
                              ),
                              Text(
                                _simId == 0 ? 'None' : 'SIM $_simId',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),

                          // Message input
                          Expanded(
                            child: TextField(
                              controller: _textController,
                              maxLines: 5,
                              minLines: 1,
                              onChanged: (value) => setState(() {}),
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                filled: true,
                                fillColor: theme.colorScheme
                                    .surfaceContainerHighest,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(28),
                                  borderSide: BorderSide.none,
                                ),
                                hintText: 'Type a message...',
                                suffixIcon: Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: IconButton.filled(
                                    onPressed: _sendMessage,
                                    icon: Icon(
                                      Icons.send,
                                      color: theme.colorScheme.onPrimary,
                                    ),
                                    tooltip: 'Send',
                                  ),
                                ),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Loading overlay for older messages (optional)
            if (_isLoading)
              Positioned.fill(
                child: Container(
                  color: Colors.black12,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No messages yet',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Send a message to start the conversation',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(ThemeData theme) {
    if (_isSelectionMode) {
      return AppBar(
        leading: IconButton(
          onPressed: () => setState(() => _selectedMessages.clear()),
          icon: const Icon(Icons.close),
        ),
        title: Text('${_selectedMessages.length} selected'),
        actions: [
          IconButton(
            onPressed: () => print('Copy ${_selectedMessages.length} messages'),
            icon: const Icon(Icons.content_copy_outlined),
            tooltip: 'Copy',
          ),
          if (_selectedMessages.length == 1)
            IconButton(
              onPressed: () => print('Forward message'),
              icon: const Icon(Icons.forward_to_inbox_outlined),
              tooltip: 'Forward',
            ),
          IconButton(
            onPressed: () {
              setState(() {
                _messages.removeWhere((m) => _selectedMessages.contains(m));
                _selectedMessages.clear();
              });
            },
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
            color: Colors.red,
          ),
        ],
      );
    }

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.address,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            widget.normalizedAddress ?? 'SMS',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => print('Call ${widget.address}'),
          icon: const Icon(Icons.call_outlined),
          tooltip: 'Call',
        ),
        IconButton(
          onPressed: () => print('More options'),
          icon: const Icon(Icons.more_vert),
          tooltip: 'More',
        ),
      ],
    );
  }

  void _showSimSelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select SIM', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.sim_card),
              title: const Text('SIM 1'),
              subtitle: const Text('Safaricom'),
              trailing: _simId == 1
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                setState(() => _simId = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.sim_card),
              title: const Text('SIM 2'),
              subtitle: const Text('Airtel'),
              trailing: _simId == 2
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                setState(() => _simId = 2);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}