export interface RayonInfoType {
  id: number;
  name: string;
  shopId: number;
 }
  
export  interface LoaderData {
    rayons: RayonInfoType[];
    message: string | null;
    magasinId: number;
  }

 
  