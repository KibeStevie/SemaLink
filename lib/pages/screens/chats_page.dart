// lib/pages/screens/chats_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sema_link/core/services/dummy_data_service.dart';
import 'package:sema_link/models/app_chat.dart';
import 'package:sema_link/pages/screens/select_contact_page.dart';
import 'package:sema_link/pages/screens/single_chat_page.dart';
import 'package:sema_link/pages/widgets/chat/chat_loading_widget.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> with WidgetsBindingObserver {
  final Set<String> _selectedThreadIds = {};
  bool get _isSelectionMode => _selectedThreadIds.isNotEmpty;
  final ScrollController _scrollController = ScrollController();

  // Load chats from dummy service
  List<AppChat> _chats = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
    _loadChats();
  }

  Future<void> _loadChats() async {
    setState(() => _isLoading = true);
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));
    _chats = DummyDataService.getChats();
    setState(() => _isLoading = false);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      print("Load more chats...");
      // TODO: Implement pagination
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  String formatChatDate(DateTime? date) {
    if (date == null) return "";
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays == 0) {
      return DateFormat('hh:mm a').format(date);
    } else if (difference.inDays < 7) {
      return DateFormat('EEE').format(date);
    } else {
      return DateFormat('dd/MM/yy').format(date);
    }
  }

  /// Navigate to single chat with proper data
  void _navigateToChat(AppChat chat) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SingleChatPage(
          threadId: chat.threadId,
          address: chat.address,
          normalizedAddress: chat.normalizedAddress,
          initialMessage: null,
        ),
      ),
    ).then((_) {
      // Refresh chats when returning
      _loadChats();
    });
  }

  /// Navigate to select contact page for new chat
  void _startNewChat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SelectContactPage(
          isForwarding: false,
          forwardMessage: null,
        ),
      ),
    ).then((_) {
      // Refresh chats when returning from contact selection
      _loadChats();
    });
  }

  void _toggleChatSelection(String threadId) {
    setState(() {
      if (_selectedThreadIds.contains(threadId)) {
        _selectedThreadIds.remove(threadId);
      } else {
        _selectedThreadIds.add(threadId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: RefreshIndicator(
        onRefresh: _loadChats,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar.medium(
              title: Text(
                  _isSelectionMode
                      ? "${_selectedThreadIds.length} selected"
                      : "Chats" // Changed from "Chat" to "Chats"
              ),
              leading: _isSelectionMode
                  ? IconButton(
                onPressed: () => setState(() => _selectedThreadIds.clear()),
                icon: const Icon(Icons.close),
              )
                  : null,
              actions: _isSelectionMode
                  ? [
                IconButton(
                  onPressed: () => print('Pin selected'),
                  icon: const Icon(Icons.push_pin),
                  tooltip: 'Pin',
                ),
                IconButton(
                  onPressed: () => print('Archive selected'),
                  icon: const Icon(Icons.archive_outlined),
                  tooltip: 'Archive',
                ),
                IconButton(
                  onPressed: () => print('Delete selected'),
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete',
                  color: Colors.red,
                ),
              ]
                  : [
                IconButton(
                  onPressed: () => print('Search'),
                  icon: const Icon(Icons.search_outlined),
                  tooltip: 'Search',
                ),
                IconButton(
                  onPressed: () => print('Settings'),
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: 'Settings',
                ),
              ],
            ),

            if (_isLoading)
              SliverToBoxAdapter(child: ChatLoadingWidget())
            else if (_chats.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('No chats yet')),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildChatTile(_chats[index]),
                  childCount: _chats.length,
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _startNewChat, // Updated to open SelectContactPage
        label: const Text('New'),
        icon: const Icon(Icons.edit_outlined),
      ),
    );
  }

  Widget _buildChatTile(AppChat chat) {
    final theme = Theme.of(context);
    final bool isSelected = _selectedThreadIds.contains(chat.threadId);
    final bool hasUnread = chat.unreadCount > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          if (_isSelectionMode) {
            _toggleChatSelection(chat.threadId);
          } else {
            _navigateToChat(chat);
          }
        },
        onLongPress: () {
          if (!_isSelectionMode) {
            _toggleChatSelection(chat.threadId);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primaryContainer
                : (hasUnread ? theme.colorScheme.surfaceContainerHighest : Colors.transparent),
            borderRadius: BorderRadius.circular(20),
            border: Border(
              bottom: BorderSide(
                color: theme.colorScheme.surfaceContainer,
                width: 0.8,
              ),
            ),
          ),
          child: Row(
            children: [
              // Avatar with selection/check state
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.primaryContainer,
                    child: isSelected
                        ? Icon(Icons.check, color: theme.colorScheme.onPrimary)
                        : chat.prefix(theme.colorScheme.onPrimaryContainer),
                  ),
                  if (chat.isPinned && !isSelected)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          Icons.push_pin,
                          size: 12,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),

              // Chat info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chat.address,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: hasUnread
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      chat.lastMessage ?? 'No messages yet',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: hasUnread
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.outline,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Date & badge
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatChatDate(chat.lastMessageDate),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: hasUnread
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (hasUnread)
                    Badge(
                      label: Text(chat.unreadCount.toString()),
                      backgroundColor: theme.colorScheme.primary,
                      textColor: theme.colorScheme.onPrimary,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}