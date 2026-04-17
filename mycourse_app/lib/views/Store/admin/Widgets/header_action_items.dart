import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../Utils/colors.dart';

class HeaderActionItems extends StatelessWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onLogoutTap;

  const HeaderActionItems({super.key, this.onProfileTap, this.onLogoutTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 40,
        maxHeight: 60,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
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
                    size: 20,
                  ),
                ),
                const Positioned(
                  top: 8,
                  right: 7,
                  child: CircleAvatar(
                    radius: 3,
                    backgroundColor: MyAppColor.errorColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Bouton Déconnexion
          IconButton(
            onPressed: onLogoutTap,
            icon: Icon(
              Iconsax.logout,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),

          // Bouton Profil
          GestureDetector(
            onTap: onProfileTap,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: 40,
                maxHeight: 60,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: MyAppColor.amberPrimary,
                        child: Icon(
                          Iconsax.user,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      Positioned(
                        bottom: 2,
                        right: 0,
                        child: CircleAvatar(
                          radius: 4,
                          backgroundColor: MyAppColor.successColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 8),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
