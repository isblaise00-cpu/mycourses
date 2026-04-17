import { io, Socket } from "socket.io-client";
import { BASE_URL } from "../constants/uri";

// Interface pour les événements du serveur vers le client
interface ServerToClientEvents {
  authenticated: (payload: { success: boolean; userId: string; userType: string }) => void;
  authError: (payload: { message: string; reconnect?: boolean }) => void;
  notifyClient: (data: any) => void;
  shopNotification: (data: ShopNotificationData) => void;
}

// Type pour les données de notification de boutique
export interface ShopNotificationData {
  type: 'orderSuccess' | 'securityThreshold' | 'insufficientStock' | 
        'orderNotFound' | 'orderAlreadyServed' | 'serverError' | 'orderInfoNotFound';
  message: string;
  orderId: number | string;
  ref?: string;
  insufficientProducts?: any[];
  products?: any[];
  error?: string;
}

// Interface pour les événements du client vers le serveur
interface ClientToServerEvents {
  authenticate: (payload: { token: string; userType: string }) => void;
  joinRoom: (payload: { room: string }) => void;
  joinShop:(payload: { room: string }) => void;
  leaveRoom: (payload: { room: string }) => void;
}

// Création du socket avec la bonne typologie des événements
const socket: Socket<ServerToClientEvents, ClientToServerEvents> = io(BASE_URL, {
  autoConnect: false,
});

export default socket;
