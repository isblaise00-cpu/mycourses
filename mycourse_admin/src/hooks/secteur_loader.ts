import axios from "axios";
import { SECTORS_URL } from "../constants/uri";
import { SecteurLoader, SecteurType } from "../constants/secteurType";
import { processImageData } from "../utils/imageUtils";

export const secteurLoader = async (): Promise<SecteurLoader> => {
  try {
    const token = localStorage.getItem("token");

    const response = await axios.get(`${SECTORS_URL}/getSecteurs`, {
      headers: {
        Authorization: `Bearer ${token}`,
      },
    });

    if (response.data && response.data.secteurs) {
      // Traiter les images base64 pour chaque secteur
      const processedSecteurs: SecteurType[] = response.data.secteurs.map(
        (secteur: SecteurType) => ({
          ...secteur,
          photo: processImageData(secteur.image_path),
        })
      );

      return {
        secteurs: processedSecteurs,
      };
    }

    return {
      secteurs: [],
    };
  } catch (error) {
    console.error("Erreur lors du chargement des secteurs:", error);
    return {
      secteurs: [],
    };
  }
};
