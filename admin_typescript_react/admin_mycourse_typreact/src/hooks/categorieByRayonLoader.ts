import axios from "axios";
import { CategoryInfoType } from "../constants/CategorieInfo";
import { CATEGORIE_URL } from "../constants/uri";

export async function CategoryLoaderById(rayonId: number) {
    try {
    const token = localStorage.getItem('token');
      const response = await axios.get<CategoryInfoType[]>(`${CATEGORIE_URL}/getCatById/${rayonId}`, {
      headers: {
        Authorization: `Bearer ${token}`
      }
    });
    if (response.data.length === 0) {
      return { 
        categories: [], 
        message: "Aucune categorie existante pour ce rayon", 
        magasinId: rayonId 
      };
    }
    return { 
      categories: response.data, 
      magasinId: rayonId, 
      message: null 
    };
} catch (error) {
    console.error('Erreur lors de la récupération des catégories:', error);
   
  }
  }

