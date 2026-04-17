import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/services/cart_service.dart';
import 'package:mycourse_app/services/notif_service.dart';
import 'package:mycourse_app/services/socket_service.dart';
import 'package:mycourse_app/views/users_views/acceuil/acceuil.dart';
import 'package:mycourse_app/views/users_views/cart/cart.dart';
import 'package:mycourse_app/views/users_views/profil/profil.dart';
import 'package:provider/provider.dart';

class BottomNav extends StatefulWidget {
  final String token;
  BottomNav({super.key, required this.token});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  int _currentIndex = 0;
  late List<Widget> _pages;
 late SocketService _socketService;
   final notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _socketService = SocketService();
    _socketService.listenForClientNotifications((data) {
      print("commande accepter par le livreur: $data");
       notificationService.showNotification(
        id: 0,
        title: 'Notification',
        body: '✅ Le livreur a accepter votre course.',
        payload: 'données_optionnelles',
      );
      });
      _socketService.listenClientRejectOrder((data) {
      print("commande refuser par le livreur: $data");
       notificationService.showNotification(
        id: 0,
        title: 'Notification',
        body: '❌ Le livreur a rejeter votre course.',
        payload: 'données_optionnelles',
      );
      });
        _socketService.listenForOrdergetByDelivere((data) {
      print("commande recuperer par le livreur: $data");
       notificationService.showNotification(
        id: 0,
        title: 'Notification',
        body: '✅ Le livreur a récuperer votre course.',
        payload: 'données_optionnelles',
      );
      });
        _socketService.listenClientOrderDelivered((data) {
      print("commande refuser par le livreur: $data");
       notificationService.showNotification(
        id: 0,
        title: 'Notification',
        body: '✅ Votre course a été livrer.',
        payload: 'données_optionnelles',
      );
      });

    _pages = [
      UsersScreen(token: widget.token),
      CartPage(token: widget.token,),
      Profil(token: widget.token),
    ];
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
       final cartService = Provider.of<CartService>(context);
    final cartItems = cartService.getCart();
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar:BottomNavigationBar(
              backgroundColor: Colors.grey.shade800,
              selectedItemColor: Colors.amber.shade900,
              unselectedItemColor: Colors.white,
              unselectedLabelStyle: TextStyle(color: Colors.white),
              selectedLabelStyle: TextStyle(color: Colors.amber.shade600),
              elevation: 1,
              onTap: _onTabTapped,
              currentIndex: _currentIndex,
              items:  [
                BottomNavigationBarItem(
                  icon: Icon(Iconsax.home),
                  label: 'Acceuil',
                ),
               BottomNavigationBarItem(
                  icon: Stack(
                  children: <Widget>[
                    Icon(Iconsax.shopping_cart),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10, left: 10),
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                        ),
                        child: Text(
                        '${cartService.getTotalQuantity()}', 
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  ],
                  ),
                  label: 'Panier',
                
                ),
                BottomNavigationBarItem(
                  icon: Icon(Iconsax.profile_2user),
                  label: 'Profil',),
               
              ],
            ),
    );
  }
}
