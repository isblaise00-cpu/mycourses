import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import App from './App.tsx'
import './index.css'
import { SocketProvider } from './context/socketContext.tsx';


const token = localStorage.getItem("token") ?? undefined;

createRoot(document.getElementById('root')!).render(
  <StrictMode>
     <SocketProvider token={token}>
    <App />
    </SocketProvider>
  </StrictMode>,
)
