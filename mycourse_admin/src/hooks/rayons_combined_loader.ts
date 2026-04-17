import axios from "axios";
import { RAYONS_URL, SECTORS_URL } from "../constants/uri";
import { RayonType } from "../constants/rayonType";
import { SecteurType } from "../constants/secteurType";
import { processImageData } from "../utils/imageUtils";

interface CombinedLoader {
  rayons: RayonType[];
  secteurs: SecteurType[];
}

export const rayonsCombinedLoader = async (): Promise<CombinedLoader> => {
  try {
    const token = localStorage.getItem("token");

    // Charger les rayons et secteurs en parallèle
    const [rayonsResponse, secteursResponse] = await Promise.all([
      axios.get(`${RAYONS_URL}/getAllRayons`, {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      }),
      axios.get(`${SECTORS_URL}/getSecteurs`, {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      }),
    ]);

    const rayons = rayonsResponse.data?.rayons || [];
    const secteurs = secteursResponse.data?.secteurs || [];

    // Traiter les images des secteurs
    const processedSecteurs: SecteurType[] = secteurs.map(
      (secteur: SecteurType) => ({
        ...secteur,
        photo: processImageData(secteur.image_path),
      })
    );
console.log('secteur procrssed' , processedSecteurs)
    return {
      rayons,
      secteurs: processedSecteurs,
    };
  } catch (error) {
    console.error("Erreur lors du chargement des données:", error);
    return {
      rayons: [],
      secteurs: [],
    };
  }
};
