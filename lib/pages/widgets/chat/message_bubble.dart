import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sema_link/models/app_message.dart';

class MessageBubble extends StatefulWidget {
  final AppMessage message;
  final bool isOutgoing;
  final bool showDateSeparator;
  final bool hide;
  final bool selected;
  final bool isHighlighted;
  final double currentScale;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isOutgoing,
    required this.showDateSeparator,
    required this.hide,
    required this.selected,
    this.isHighlighted = false,
    required this.currentScale,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = widget.message;

    // Format timestamp
    final time = DateFormat('h:mm a').format(
      DateTime.fromMillisecondsSinceEpoch(message.date),
    );

    return Column(
      children: [
        // Date separator
        if (widget.showDateSeparator)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              _formatDateSeparator(message.date),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),

        // Message bubble
        AnimatedOpacity(
          opacity: widget.hide ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: Transform.scale(
            scale: widget.currentScale,
            alignment: widget.isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: EdgeInsets.only(
                left: widget.isOutgoing ? 60 : 12,
                right: widget.isOutgoing ? 12 : 60,
                bottom: 8,
              ),
              child: Row(
                mainAxisAlignment: widget.isOutgoing
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                children: [
                  if (!widget.isOutgoing) ...[
                    // Avatar for incoming - FIXED: Handle empty address
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: _buildAvatarText(theme),
                    ),
                    const SizedBox(width: 8),
                  ],

                  // Bubble content
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: widget.selected
                            ? theme.colorScheme.secondaryContainer
                            : widget.isHighlighted
                            ? theme.colorScheme.tertiaryContainer
                            : widget.isOutgoing
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                        border: widget.isHighlighted
                            ? Border.all(
                          color: theme.colorScheme.tertiary,
                          width: 2,
                        )
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Message text
                          Text(
                            message.body,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: widget.isOutgoing || widget.selected
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Timestamp & status
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                time,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: widget.isOutgoing || widget.selected
                                      ? theme.colorScheme.onPrimary.withOpacity(0.8)
                                      : theme.colorScheme.outline,
                                ),
                              ),
                              if (widget.isOutgoing) ...[
                                const SizedBox(width: 4),
                                _buildStatusIcon(theme),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (widget.isOutgoing) const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarText(ThemeData theme) {
    final address = widget.message.address;

    // FIXED: Check if address is not empty before trying to get substring
    if (address.isNotEmpty && address != "unknown") {
      // Get first character, handling potential emoji or special chars
      final firstChar = address.substring(0, 1).toUpperCase();
      return Text(
        firstChar,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
        ),
      );
    } else {
      // Return default icon for empty or unknown addresses
      return Icon(
        Icons.person_outline,
        size: 16,
        color: theme.colorScheme.onPrimaryContainer,
      );
    }
  }

  Widget _buildStatusIcon(ThemeData theme) {
    switch (widget.message.status) {
      case MessageStatus.pending:
        return Icon(Icons.access_time, size: 14, color: theme.colorScheme.onPrimary.withOpacity(0.8));
      case MessageStatus.sent:
        return Icon(Icons.check, size: 14, color: theme.colorScheme.onPrimary.withOpacity(0.8));
      case MessageStatus.delivered:
        return Icon(Icons.done_all, size: 14, color: theme.colorScheme.onPrimary.withOpacity(0.8));
      case MessageStatus.failed:
        return Icon(Icons.error_outline, size: 14, color: Colors.red[300]);
      default:
        return const SizedBox.shrink();
    }
  }

  String _formatDateSeparator(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();

    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today';
    }

    final yesterday = now.subtract(const Duration(days: 1));
    if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday';
    }

    return DateFormat('MMMM d, yyyy').format(date);
  }
}