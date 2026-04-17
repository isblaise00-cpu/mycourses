import axios from "axios";
import { deliveryLoader } from "../constants/DelivereType";
import { DELIVER_URL } from "../constants/uri";

export async function deliverLoader(): Promise<deliveryLoader> {
  try {
    const response = await axios.get(`${DELIVER_URL}/all`);
    if (response.data.success) {
      console.log("liveur recuperer", response.data.deliveres);
      return {
        deliveres: response.data.deliveres,
        message: null,
      };
    }
    return {
      deliveres: [],
      message: "Aucun livreur existante pour le moment",
    };
  } catch (err: unknown) {
    if (axios.isAxiosError(err)) {
      throw new Error(
        err.message || "Erreur lors de la récupération des livreurs"
      );
    } else if (err instanceof Error) {
      throw new Error(
        err.message || "Erreur lors de la récupération des livreurs"
      );
    } else {
      throw new Error("Erreur lors de la récupération des livreurs");
    }
  }
}
