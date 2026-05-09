import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sema_link/models/app_chat.dart';
import 'package:sema_link/pages/widgets/chat/chat_loading_widget.dart';
import 'package:sema_link/pages/widgets/chat/privacy_vault_tile.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> with WidgetsBindingObserver, RouteAware {
  final Set<String> _selectedThreadIds = {} ;
  bool get _isSelectionMode => _selectedThreadIds.isNotEmpty;
  final ScrollController _scrollController = ScrollController();

  final List<AppChat> chats = [
    AppChat(
      threadId: "1",
      address: "John Doe",
      normalizedAddress: "+254712345678",
      lastMessage: "Hey, are we meeting today?",
      lastMessageDate: DateTime.now().subtract(const Duration(minutes: 5)),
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
      lastMessageDate: DateTime.now().subtract(const Duration(hours: 1)),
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
      lastMessageDate: DateTime.now().subtract(const Duration(hours: 3)),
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
      lastMessageDate: DateTime.now().subtract(const Duration(days: 1)),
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
      lastMessageDate: DateTime.now().subtract(const Duration(minutes: 30)),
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
      lastMessageDate: DateTime.now().subtract(const Duration(days: 7)),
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
      recentMessages: [
        "Hello",
      ],
    ),
  ];
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      print("Coming to init state");
    }); 
  }

  void _onScroll () {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
      print("On scroll is working");
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String formatChatDate(DateTime? date) {
    if (date == null) return "";

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return DateFormat('hh:mm a').format(date);
    } else if (difference.inDays < 7) {
      return DateFormat('EEE').format(date); // Mon, Tue
    } else {
      return DateFormat('dd/MM/yy').format(date);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: RefreshIndicator(
          onRefresh: () async {
            print("Refresh indicator");
          },
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverAppBar.medium(
                title: Text( _isSelectionMode
                    ? "${_selectedThreadIds.length} selected"
                    : "Chat"
                ),
                leading: _isSelectionMode
                 ? IconButton(
                    onPressed: () {
                      print("Leading tapped");
                    },
                    icon: const Icon(Icons.close),
                ) : null,
                actions: _isSelectionMode
                ? [
                  IconButton(
                    onPressed: (){
                      print("Action 1");
                    },
                    icon: Icon(Icons.push_pin),
                  ),

                  IconButton(
                    onPressed: (){
                      print("Action 1");
                    },
                    icon: Icon(Icons.archive_outlined),
                  ),

                  IconButton(
                    onPressed: (){
                      print("Action 1");
                    },
                    icon: Icon(Icons.playlist_remove_outlined),
                  ),

                  IconButton(
                    onPressed: (){
                      print("Action 1");
                    },
                    icon: Icon(Icons.delete_outline),
                  ),
                ]
                : [
                    IconButton(
                      onPressed: (){
                        print("Action 1");
                      },
                      icon: Icon(Icons.search_outlined),
                    ),
                    IconButton(
                      onPressed: (){
                        print("Action 1");
                      },
                      icon: Icon(Icons.settings_outlined),
                    ),
                  ]
              ),
              SliverList(
                  delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return _buildChatTile(chats[index]);
                      },
                    childCount: chats.length,
                  ),

              )
            ],
          )
      ),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: (){
            print("New Floating Action Button tapped");
          },
          label: const Text('New'),
        icon: const Icon(Icons.edit_outlined),
      ),
    );
  }

  Widget _buildPermissionsPrompt(BuildContext context){
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(32),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock_person_outlined,
            size: 80,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 32,),
          Text(
              "Messaging & Privacy features off",
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 16,),
          const Text(
            "To manage your messages and enable real-time balance masking, SemaLink need to be your default messenger",
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 50,),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: (){
                  print("Set as default");
                },
                child: const Text("Set as a Default App")
            ),
          ),
          const SizedBox(height: 40,),
          OutlinedButton(
              onPressed: (){
                print("object");
              },
              child: const Text("I only need this.")
          )
        ],
      ),
    );
  }

  Widget _buildChatTile(AppChat chat){
    final theme = Theme.of(context);
    final bool isSelected = _selectedThreadIds.contains(chat.threadId);
    final bool hasUnread = chat.unreadCount > 0;

    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: (){
          print("On pressed");
        },
        onLongPress: (){
          print("On long pressed");
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primaryContainer
                : (hasUnread ? theme.colorScheme.primaryContainer : Colors.transparent),
            borderRadius: BorderRadius.circular(20),
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.surfaceContainer, width: 0.8)
            )
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: isSelected
                    ? theme.colorScheme.primary
                        : (hasUnread ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant) ,
                    child: isSelected
                      ? Icon(Icons.check, color: theme.colorScheme.onPrimary,)
                        : chat.prefix(hasUnread ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant),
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
                            border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
                          ),
                          child: Icon(Icons.push_pin, size: 12, color: theme.colorScheme.primary,),
                        )
                    ),

                ],
              ),
              const SizedBox(width: 16,),
              Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4,),
                      Text(
                        chat.recentMessages.last,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isSelected
                              ? theme.colorScheme.onPrimaryContainer
                              : (hasUnread ? theme.colorScheme.onSurface : theme.colorScheme.outline)
                        ),
                      )
                    ],
                  )
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatChatDate(chat.lastMessageDate),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: hasUnread
                          ? theme.colorScheme.primary : theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8,),
                  if (hasUnread)
                    Badge(
                  label: Text(chat.unreadCount.toString()),
                  backgroundColor: theme.colorScheme.primary,
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
