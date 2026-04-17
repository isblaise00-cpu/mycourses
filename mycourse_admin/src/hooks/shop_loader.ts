import axios from "axios";
import { AUTH_URL } from "../constants/uri";
import { ShopLoader } from "../constants/shopType";

export async function shopLoader(): Promise<ShopLoader> {
  try {
    const response = await axios.get(`${AUTH_URL}/shop-list`);
    if (response.data.success) {
      console.log("shop recuperer", response.data);
      return {
        shops: response.data.shops,
        message: null,
      };
    }
    return {
      shops: [],
      message: "Aucun supermarché existante pour le moment",
    };
  } catch (err: unknown) {
    if (axios.isAxiosError(err)) {
      throw new Error(
        err.message || "Erreur lors de la récupération des boutiques"
      );
    } else if (err instanceof Error) {
      throw new Error(
        err.message || "Erreur lors de la récupération des boutiques"
      );
    } else {
      throw new Error("Erreur lors de la récupération des boutiques");
    }
  }
}
