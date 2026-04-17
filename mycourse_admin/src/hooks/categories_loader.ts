import axios from "axios";
import { CATEGORIES_URL } from "../constants/uri";
import { CategorieLoader } from "../constants/categorieType";

export const categoriesLoader = async (): Promise<CategorieLoader> => {
  try {
    const token = localStorage.getItem("token");

    // Récupérer toutes les catégories et la hiérarchie en parallèle
    const [categoriesResponse, hierarchyResponse] = await Promise.all([
      axios.get(`${CATEGORIES_URL}/all`, {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      }),
      axios.get(`${CATEGORIES_URL}/hierarchy`, {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      }),
    ]);

    const categories = categoriesResponse.data?.categories || [];
    const hierarchyData = hierarchyResponse.data || {};

    return {
      categories,
      hierarchie: hierarchyData.hierarchie || [],
      secteurs: hierarchyData.secteurs || [],
      rayons: hierarchyData.rayons || [],
    };
  } catch (error) {
    console.error("Erreur lors du chargement des catégories:", error);
    return {
      categories: [],
      hierarchie: [],
      secteurs: [],
      rayons: [],
    };
  }
};
