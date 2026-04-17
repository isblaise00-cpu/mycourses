

import axios from "axios";
import { FetchData } from "./FetchData";
import { ORDER_URL } from "../constants/uri";   
import { OrderLoaderData, OrderType } from "../constants/orderInfoType";

export async function OrderLoader(): Promise<OrderLoaderData> {
 
    const token = localStorage.getItem('token');
    const shopData = await FetchData();  
    const magasinId = shopData.id;
      const response = await axios.get<OrderType[]>(`${ORDER_URL}/shop/orders/${magasinId}`, {
      headers: {
        Authorization: `Bearer ${token}`
      }
    });
    if (response.data.length === 0) {
      return { 
        orders: [], 
        message: "Aucune commande existante pour le moment", 
        magasinId: magasinId 
      };
    }
    console.log('commande recupereeeeeeee',response.data)
    return { 
      orders: response.data, 
      magasinId: magasinId, 
      message: null 
    };
  }