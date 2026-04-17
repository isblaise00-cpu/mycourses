import 'package:flutter/material.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService with ChangeNotifier {
  // Implémentation du pattern singleton
  static final SocketService _instance = SocketService._internal();
  
  factory SocketService() {
    return _instance;
  }
  
  SocketService._internal();
  
  // Variables d'instance
  IO.Socket? socket;
  String? userToken;
  bool isAuthenticated = false;
  String? userId;
  String? userType;
  String currentRoom = "public";
  Duration tokenValidityDuration = Duration(hours: 24); // Durée de validité du token
  DateTime? lastAuthTime;

  void connect() {
    if (socket != null) {
      print("🔄 Socket déjà initialisé, déconnexion préalable...");
      socket!.disconnect();
    }
    
    socket = IO.io('http://92.113.29.125:5000', <String, dynamic>{
      'transports': ['websocket', 'polling'],
      'autoConnect': false,
    });

    socket!.connect();

    socket!.onConnect((_) {
      print("✅ Socket connecté à la room publique !");
      
      // Rejoindre explicitement la room publique
      socket!.emit('joinRoom', {'room': 'public'});
      currentRoom = "public";
      
      // Vérifier si un token valide existe déjà
      _checkAndRestoreSession();
      
      notifyListeners();
    });

    // Écouteur pour l'authentification réussie
    socket!.on('authenticated', (data) {
      isAuthenticated = true;
      userId = data['userId'].toString();
      lastAuthTime = DateTime.now();
      
      if (data['userType'] == 'livreur') {
        print("✅ Livreur authentifié et rejoint la room: ${data['roomId']}");
      } else {
        print("✅ Client authentifié avec ID: $userId");
      }
      
      notifyListeners();
    });

    socket!.onAny((event, data) {
      print("📡 Événement socket reçu: $event");
      print("📡 Données: $data");
    });
    
    socket!.on('authError', (data) {
      print("❌ Erreur d'authentification: ${data['message']}");
      isAuthenticated = false;
      userToken = null; // Réinitialiser le token car il est probablement invalide
      notifyListeners();
    });

    socket!.onDisconnect((_) {
      print("❌ Socket déconnecté !");
      // Ne pas réinitialiser isAuthenticated pour permettre une reconnexion automatique
      notifyListeners();
    });
    
    socket!.onConnectError((data) => print("⚠️ Erreur de connexion : $data"));
    socket!.onError((data) => print("🔥 Erreur socket : $data"));
  }

  // Vérifier si une session précédente peut être restaurée
  void _checkAndRestoreSession() {
    if (userToken != null && userId != null && userType != null) {
      bool tokenStillValid = true;
      
      // Vérifier si le token est encore valide basé sur le temps écoulé
      if (lastAuthTime != null) {
        final now = DateTime.now();
        tokenStillValid = now.difference(lastAuthTime!) < tokenValidityDuration;
      }
      
      if (tokenStillValid) {
        print("🔄 Restauration de la session avec token existant");
        joinDirectRoom(userToken!, userType!, userId!);
      } else {
        print("⚠️ Token expiré, authentification requise");
        // Optionnel: demander une réauthentification
      }
    }
  }

  // 🔹 Rejoindre directement une room avec un token existant
void joinDirectRoom(String token, String type, String id) {
  if (socket != null && socket!.connected) {
    // Stocker les informations
    userToken = token;
    userType = type;
    userId = id;
    
    // Quitter la room actuelle
    socket!.emit('leaveRoom', {'room': currentRoom});
    
    // Utiliser le bon format de room
    String targetRoom = type == 'livreur' ? 'livreur_' + id : 'user_' + id;
    
    socket!.emit('joinDirectRoom', {
      'token': token,
      'userType': type,
      'userId': id,
      'room': targetRoom
    });
    
    currentRoom = targetRoom;
    isAuthenticated = true;
    print("🔄 Rejoindre directement la room $targetRoom avec token existant");
    notifyListeners();
  }
}

  // 🔹 Mise à jour du token après connexion de l'utilisateur
  void authenticate(String token, {String? type = "client"}) {
    if (socket != null && socket!.connected) {
      userToken = token;
      userType = type;
      
      // Quitter la room publique
      socket!.emit('leaveRoom', {'room': 'public'});
      
      // Authentifier et rejoindre la room appropriée
      socket!.emit('authenticate', {
        'token': token,
        'userType': type
      });
      
      lastAuthTime = DateTime.now();
      print("🔄 Socket authentifié avec le token pour $type !");
    }
    
    // Écouteur pour l'authentification réussie (si pas déjà configuré)
    if (socket != null && !isAuthenticated) {
      socket!.on('authenticated', (data) {
        isAuthenticated = true;
        userId = data['userId'].toString();
        
        // Mise à jour de la room actuelle
        currentRoom = data['userType'] == 'livreur' ? 'livreurs' : 'clients';
        
        print("✅ ${data['userType'] == 'livreur' ? 'Livreur' : 'Client'} authentifié !");
        print("✅ Room actuelle: $currentRoom");
        
        notifyListeners();
      });
    }
  }

  // 🔹 Rejoindre manuellement le salon du livreur (compatibilité avec l'ancien système)
  void joinLivreurRoom(String livreurId) {
    if (socket != null && socket!.connected) {
      socket!.emit('joinLivreur', livreurId);
      print("📦 Demande pour rejoindre la room livreur_$livreurId");
    }
  }

  // 🔹 Déconnexion complète
  void disconnect() {
    if (socket != null) {
      socket!.disconnect();
      socket = null;
      isAuthenticated = false;
      userId = null;
      userToken = null;
      lastAuthTime = null;
      print("🔌 Déconnexion complète !");
      notifyListeners();
    }
  }

  // 🔹 Écouter les nouvelles commandes (pour les livreurs)
  void listenForNewOrders(Function(dynamic) callback) {
    socket?.on('newOrder', (data)=> {
      print("📦 Nouvelle commande reçue: ${data['id']}"),
      callback(data),
    });
  }
  
  void logout() {
    if (socket != null && socket!.connected) {
      // Quitter la room authentifiée
      if (isAuthenticated) {
        socket!.emit('leaveRoom', {'room': currentRoom});
      }
      
      // Réinitialiser l'état d'authentification
      isAuthenticated = false;
      userId = null;
      userToken = null;
      lastAuthTime = null;
      
      // Rejoindre la room publique
      socket!.emit('joinRoom', {'room': 'public'});
      currentRoom = "public";
      
      print("🔙 Retour à la room publique");
      notifyListeners();
    }
  }

 void listenForClientNotifications(Function(dynamic) callback) {
  socket?.on('notifyClient', (data) {
    print("📥 Notification reçue : ${data['message']}");
    callback(data);
  });
 }

  void listenForOrdergetByDelivere(Function(dynamic) callback) {
  socket?.on('notifyClientOrderTake', (data) {
    print("📥 Notification reçue : ${data['message']}");
    callback(data);
  });
 }
   void listenClientRejectOrder(Function(dynamic) callback) {
  socket?.on('rejectOrder', (data) {
    print("📥 Notification reçue : ${data['message']}");
    callback(data);
  });
 }

    void listenClientOrderDelivered(Function(dynamic) callback) {
    socket?.on('orderServed', (data) {
    print("📥 Notification reçue : ${data['message']}");
    callback(data);
  });
 }
  
  // 🔹 Vérifier si le socket est connecté
  bool isConnected() {
    return socket != null && socket!.connected;
  }
  
  // 🔹 Vérifier si le token est toujours valide
  bool isTokenValid() {
    if (lastAuthTime == null || userToken == null) return false;
    return DateTime.now().difference(lastAuthTime!) < tokenValidityDuration;
  }
}