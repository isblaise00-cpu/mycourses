import TopCommande from "../../components/commande/TopCommande"
import TableCommande from "../../components/commande/TableCommande"
import { useEffect, useState } from "react";
import { useLoaderData } from "react-router-dom";
import { OrderLoaderData, OrderType } from "../../constants/orderInfoType";
import ViewCommande from "../../components/commande/viewcommande";
import Modalproduct from "../../components/product/Modalproduct";
import { toast } from "sonner";
import { ShopNotificationData } from "../../socket/socket";
import { useSocket } from "../../context/socketContext";



const Commande = () => {
  const { orders: initialOrders, message } = useLoaderData() as OrderLoaderData;
  const [orders, setOrders] = useState<OrderType[]>(initialOrders);
  const { socket, isConnected } = useSocket();
  const [isModalView, setIsModalView] = useState(false);
  const [searchQuery, setSearchQuery] = useState("");
  const [selectedDate, setSelectedDate] = useState<string>("");
  const [orderToView, setOrderToView] = useState<OrderType>({
    id: 0,
    ref: "",
    user: {
      name: "",
      phone: "",
    },
    products: [],
    total: "0",
    delivery_adresse: "",
    created_at: "",
    code_retrait: "",
    status: "",
    served_at: "",
  });

  const handleShowOrdersDetails = (order: OrderType) => {
    setIsModalView(true);
    setOrderToView(order);
  };

  // const handleServeOrder = async (orderId: number) => {
  //   setIsLoading(true);
  //   try {
  //     const response = await fetch(`${ORDER_URL}/serve/${orderId}`, {
  //       method: 'POST',
  //       headers: {
  //         'Content-Type': 'application/json',
  //       },
  //     });

  //     const data = await response.json();

  //     if (data.success) {
  //       // Mettre à jour le statut de la commande localement
       
  //       navigate('.', { replace: true });
  //       setOrderToView(prev => ({ ...prev, status: 'Commande récupérer' }));
  //       toast.success('Commande servie avec succès !');

  //       // Afficher les avertissements de stock si présents
  //       if (data.warnings) {
  //         toast.warning(data.warnings.message);
  //       }
  //     } else {
  //       // Gérer les différents types d'erreurs
  //       if (data.insufficientProducts) {
  //         const products = data.insufficientProducts
  //           .map((p: any) => `${p.name} (Demandé: ${p.requested}, Disponible: ${p.available})`)
  //           .join(', ');
  //         toast.error(`Stock insuffisant pour : ${products}`);
  //       } else {
  //         toast.error(data.message || 'Erreur lors du service de la commande');
  //       }
  //     }
  //   } catch (error) {
  //     toast.error('Erreur de connexion au serveur');
  //   } finally {
  //     setIsLoading(false);
  //   }
  // };

   // Fonction pour gérer les notifications de la boutique
   const handleShopNotification = (data: ShopNotificationData) => {
    console.log('Notification reçue:', data);
    
    switch (data.type) {
      case 'orderSuccess':
        toast.success(`Commande ${data.ref} servie avec succès!`);
        updateOrderStatus(data.orderId, 'Récuperer');
        break;
        
      case 'securityThreshold':
        toast.warning(`Attention: Seuil de sécurité dépassé pour certains produits de la commande ${data.ref}`);
        // On pourrait ouvrir une modal spécifique ici pour afficher les détails
        break;
        
      case 'insufficientStock':
        toast.error(`Stock insuffisant pour la commande ${data.ref}`);
        // Afficher les détails des produits concernés
        if (data.insufficientProducts && data.insufficientProducts.length > 0) {
          const productNames = data.insufficientProducts.map(p => p.name).join(', ');
          toast.error(`Produits en rupture: ${productNames}`);
        }
        break;
        
      case 'orderNotFound':
        toast.error(`Commande introuvable (ID: ${data.orderId})`);
        break;
        
      case 'orderAlreadyServed':
        toast.info(`La commande ${data.ref} a déjà été servie`);
        break;
        
      case 'serverError':
        toast.error(`Erreur serveur: ${data.message}`);
        console.error('Détails de l\'erreur:', data.error);
        break;
        
      default:
        console.log('Notification non gérée:', data);
        break;
    }
  };
  
  // Fonction pour mettre à jour le statut d'une commande dans l'état local
  const updateOrderStatus = (orderId: number | string, newStatus: string) => {
    setOrders(prevOrders => 
      prevOrders.map(order => 
        order.id === Number(orderId) 
          ? { ...order, status: newStatus } 
          : order
      )
    );
  };

  // Configurer les écouteurs d'événements socket
  useEffect(() => {
    if (isConnected && socket) {
      socket.on('shopNotification', handleShopNotification);
    } else {
      console.log("Socket non connecté ou non disponible.");
    }
  
    return () => {
      if (socket) {
        socket.off('shopNotification', handleShopNotification);
      }
    };
  }, [isConnected, socket]);

  

  const handleSearch = (query: string) => {
    setSearchQuery(query);
  };

  const handleDateChange = (date: string) => {
    setSelectedDate(date);
  };


  const filteredOrders = orders.filter((order) => {

    const nameMatches = order.user.name.toLowerCase().includes(searchQuery.toLowerCase());
    const dateMatches = selectedDate
      ? new Date(order.created_at).toISOString().split("T")[0] === selectedDate
      : true;

    return nameMatches && dateMatches;
  });

  return (
    <div className="p-5">
      <TopCommande onSearch={handleSearch} onDateChange={handleDateChange} />
      {message ? (
        <div className="flex items-center justify-center pt-10">
          <p className="text-sm text-red-500 p-5">{message}</p>
        </div>
      ) : (

        <>
          {filteredOrders.length === 0 ? (
            <div className="flex items-center justify-center pt-10">
              <p className="text-sm text-red-500 p-5">Aucune commande trouvé.</p>
            </div>
          ) : (
            <TableCommande orders={filteredOrders} onView={handleShowOrdersDetails} />
          )}
        </>

      )}

      {isModalView && (
        <Modalproduct isOpen={isModalView} onClose={() => setIsModalView(false)}>
          <h4 className='text-lg font-bold'>Détails de la commande</h4>
          <ViewCommande order={orderToView}  />
        </Modalproduct>
      )}
    </div>
  )
}

export default Commande