export interface CategoryInfoType {
    id: number;
    name: string;
    shopId: number;
    rayon_name?: string;
    rayon_id : number
      // Ajoutez d'autres propriétés selon votre API
    }
    
  export  interface LoaderCategoryData {
      categories: CategoryInfoType[];
      message: string | null;
      magasinId: number;
    }

    export interface ApiCategorieResponse {
      message: string;
      categorie: {
          id: number;
          name: string;
          shopId: number;
          rayon_name? : string;
          rayon_id: number;
      };
  }