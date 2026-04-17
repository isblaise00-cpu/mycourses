import React, { createContext, useContext, useEffect, useState } from "react";
import socket from "../socket/socket";


interface SocketContextType {
  socket: typeof socket;
  isConnected: boolean;
}

const SocketContext = createContext<SocketContextType | undefined>(undefined);

export const SocketProvider: React.FC<{ children: React.ReactNode; token?: string }> = ({
  children,
  token,
}) => {
  const [isConnected, setIsConnected] = useState(false);

  useEffect(() => {
    if (token) {
      socket.auth = { token };
    }

    socket.connect();

    socket.on("connect", () => {
      setIsConnected(true);
      console.log("✅ Socket connecté");
    });

    socket.on("disconnect", () => {
      setIsConnected(false);
      console.log("❌ Socket déconnecté");
    });

    return () => {
      socket.off("connect");
      socket.off("disconnect");
    };
  }, [token]);

  return (
    <SocketContext.Provider value={{ socket, isConnected }}>
      {children}
    </SocketContext.Provider>
  );
};

export const useSocket = (): SocketContextType => {
  const context = useContext(SocketContext);
  if (!context) {
    throw new Error("useSocket doit être utilisé dans un SocketProvider");
  }
  return context;
};
