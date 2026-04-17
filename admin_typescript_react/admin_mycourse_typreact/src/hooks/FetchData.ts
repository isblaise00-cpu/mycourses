import axios from "axios";
import { AUTH_URL } from "../constants/uri";

export async function FetchData() {
  try {
      const token = localStorage.getItem('token');
      if (!token) {
          throw new Error('No token found');
      }

      const response = await axios.get(`${AUTH_URL}/shop`, {
          headers: {
              Authorization: `Bearer ${token}`
          }
      });

      // Puisque mon backend renvoie { success: true, shop: {...} }
      if (response.data.success && response.data.shop) {
        console.log('Shop data:', response.data.shop);
          return response.data.shop;
      }

      throw new Error(response.data.message || 'Failed to fetch shop data');
  } catch (error) {
      console.error('Error fetching shop data:', error);
      throw error;
  }
}
