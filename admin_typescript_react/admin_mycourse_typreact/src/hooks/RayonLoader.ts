import { RAYON_URL } from "../constants/uri";
import axios from "axios";
import { FetchData } from "./FetchData";
import { LoaderData, RayonInfoType } from "../constants/RayonInfo";


export async function RayonLoader(): Promise<LoaderData> {
 
      const token = localStorage.getItem('token');
      const shopData = await FetchData();  
      const magasinId = shopData.id;
        const response = await axios.get<RayonInfoType[]>(`${RAYON_URL}/${magasinId}`, {
        headers: {
          Authorization: `Bearer ${token}`
        }
      });
      if (response.data.length === 0) {
        return { 
          rayons: [], 
          message: "Aucun rayon existant", 
          magasinId: magasinId 
        };
      }
      console.log('rayon loader',response.data)
      return { 
        rayons: response.data, 
        magasinId: magasinId, 
        message: null
      };
    }



