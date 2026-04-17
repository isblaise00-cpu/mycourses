import axios from "axios";
import { LOGIN_URL } from "../constants/uri";

export async function FetchData() {
  try {
    const token = localStorage.getItem("token");
    if (!token) {
      throw new Error("No token found");
    }

    const response = await axios.get(`${LOGIN_URL}/user-data`, {
      headers: {
        Authorization: `Bearer ${token}`,
      },
    });

    // Puisque mon backend renvoie { success: true, shop: {...} }
    if (response.data.success && response.data.user) {
      console.log("admin data:", response.data.user);
      return response.data.user;
    }

    throw new Error(response.data.message || "Failed to fetch shop data");
  } catch (error) {
    console.error("Error fetching shop data:", error);
    throw error;
  }
}
