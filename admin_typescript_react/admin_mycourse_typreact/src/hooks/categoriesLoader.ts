import axios from "axios";
import { FetchData } from "./FetchData";
import { CategoryInfoType, LoaderCategoryData } from "../constants/CategorieInfo";
import { CATEGORIE_URL } from "../constants/uri";

export async function CategoryLoader(): Promise<LoaderCategoryData> {
 
    const token = localStorage.getItem('token');
    const shopData = await FetchData();  
    const magasinId = shopData.id;
      const response = await axios.get<CategoryInfoType[]>(`${CATEGORIE_URL}/${magasinId}`, {
      headers: {
        Authorization: `Bearer ${token}`
      }
    });
    if (response.data.length === 0) {
      return { 
        categories: [], 
        message: "Aucune categorie existante pour le moment", 
        magasinId: magasinId 
      };
    }
    return { 
      categories: response.data, 
      magasinId: magasinId, 
      message: null 
    };
  }

 