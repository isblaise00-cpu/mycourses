import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class HeaderActionItems extends StatelessWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onLogoutTap;

  const HeaderActionItems({super.key, this.onProfileTap, this.onLogoutTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40, maxHeight: 60),
      child: Row(
        children: [
          // Notifications
          SizedBox(
            width: 30,
            height: 30,
            child: Stack(
              children: [
                IconButton(
                  onPressed: () {
                    // Action pour les notifications
                  },
                  icon: Icon(
                    Iconsax.notification,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
                const Positioned(
                  top: 10,
                  right: 1,
                  child: CircleAvatar(radius: 4, backgroundColor: Colors.red),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          GestureDetector(
            onTap: onProfileTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 50, maxHeight: 60),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: Colors.amber.shade100,
                        child: Icon(
                          Iconsax.user,
                          color: Colors.amber.shade900,
                          size: 16,
                        ),
                      ),
                      Positioned(
                        bottom: 2,
                        right: 0,
                        child: CircleAvatar(
                          radius: 4,
                          backgroundColor: Colors.green.shade500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
