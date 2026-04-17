import { PRODUCT_URL } from "../constants/uri";
import axios from "axios";
import { FetchData } from "./FetchData";
import { ProductLoaderData } from "../constants/productInfoType";


export async function ProductsLoader(): Promise<ProductLoaderData> {
 
      const token = localStorage.getItem('token');
      const shopData = await FetchData();  
      const magasinId = shopData.id;
        const response = await axios.get(`${PRODUCT_URL}/products/shop/${magasinId}`, {
        headers: {
          Authorization: `Bearer ${token}`
        }
      });
      if (response.data.length === 0) {
        return { 
          products: [], 
          message: "Aucun produit existant", 
          magasinId: magasinId 
        };
      }
      console.log('produit recupereeeeeeee',response.data)
      return { 
        products: response.data, 
        magasinId: magasinId, 
        message: null 
      };
    }