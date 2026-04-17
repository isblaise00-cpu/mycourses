import axios from "axios";
import { RAYONS_URL } from "../constants/uri";
import { RayonLoader } from "../constants/rayonType";

export const rayonLoader = async (): Promise<RayonLoader> => {
  try {
    const token = localStorage.getItem("token");

    const response = await axios.get(`${RAYONS_URL}/getAllRayons`, {
      headers: {
        Authorization: `Bearer ${token}`,
      },
    });

    if (response.data && response.data.rayons) {
      return {
        rayons: response.data.rayons,
      };
    }

    return {
      rayons: [],
    };
  } catch (error) {
    console.error("Erreur lors du chargement des rayons:", error);
    return {
      rayons: [],
    };
  }
};
