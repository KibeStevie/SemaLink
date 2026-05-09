import 'package:flutter/material.dart';
import 'package:sema_link/models/app_chat.dart';

class PrivacyVaultTile extends StatelessWidget {
  final AppChat chat;
  final Set<String> selectedThreadIds;
  const PrivacyVaultTile({super.key, required this.chat, required this.selectedThreadIds});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isSelected = selectedThreadIds.contains(chat.threadId);

    return GestureDetector(
      onTap: (){
        print("Pressed Gesture in privacy vault tile");
      },
      onLongPress: (){
        print("Long pessed in privacy vault tile");
      },
      child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          border: Border.all(width: 1.5)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 8,),
                Text(
                  chat.address,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: ShapeDecoration(
                      shape: StadiumBorder(side: BorderSide())
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(blurRadius: 4, spreadRadius: 1)
                          ]
                        ),
                      ),
                      const SizedBox(width: 6,),
                      Text(
                        "SECURE VIEW",
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 20,),

            // Text(
            //   summary.action == "Checked balance"
            //       ? "Amount balance check performed" : "${summary.action} ${summary.amount} to ${summary.name}",
            //   style: theme.textTheme.titleMedium?.copyWith(
            //     fontWeight: FontWeight.bold,
            //     color: theme.colorScheme.onSurface
            //   ),
            // ),
            const SizedBox(height: 8,),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8)
                  ),
                  child: Row(
                    children: [
                      Text("Balance", style: theme.textTheme.bodySmall,),
                      Container(
                        width: 60,
                        height: 10,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),

                      // summary.isBalanceCheck
                      // ? const SizedBox.shrink()
                      //     : TextButton.icon(
                      //     onPressed: (){
                      //       print("Summary button pressed");
                      //     },
                      //   style: TextButton.styleFrom(
                      //     foregroundColor: Colors.white,
                      //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      //     padding: const EdgeInsets.symmetric(horizontal: 16),
                      //   ),
                      //   icon: const Icon(Icons.visibility_outlined, size: 16,),
                      //     label: const Text("Receipt", style: TextStyle(fontWeight: FontWeight.bold,),
                      // )
                      // ),
                    ],
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
