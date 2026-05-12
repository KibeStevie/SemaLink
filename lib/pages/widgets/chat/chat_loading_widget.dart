// lib/pages/widgets/chat/chat_loading_widget.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ChatLoadingWidget extends StatefulWidget {
  final bool isEmptyState;
  const ChatLoadingWidget({super.key, this.isEmptyState = false});

  @override
  State<ChatLoadingWidget> createState() => _ChatLoadingWidgetState();
}

class _ChatLoadingWidgetState extends State<ChatLoadingWidget> {
  Timer? _timer;
  bool stopShimmer = false;

  @override
  void initState() {
    super.initState();
    // Optional: Auto-stop shimmer after timeout (if needed)
    _timer = Timer(const Duration(seconds: 5), () {
      if (mounted && widget.isEmptyState) {
        setState(() => stopShimmer = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _buildLoadingState(theme);
  }

  Widget _buildLoadingState(ThemeData theme) {
    if (stopShimmer) {
      return Center(
        child: Text(
          "No conversations yet",
          style: theme.textTheme.bodyMedium,
        ),
      );
    }

    // ✅ Use Shimmer with Column (not ListView) - parent handles scrolling
    return Shimmer.fromColors(
      baseColor: theme.colorScheme.surfaceContainerHighest,
      highlightColor: theme.colorScheme.surface,
      child: Column(
        children: List.generate(
          10, // Number of skeleton items
              (index) => _buildShimmerChatTile(theme),
        ),
      ),
    );
  }

  Widget _buildShimmerChatTile(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Avatar placeholder
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 16),

            // Message preview placeholders
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 120,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),

            // Date placeholder
            Container(
              width: 40,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}