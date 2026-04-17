export interface ProductType {
    id ?:number;
    rayonName ?:string;
    categorieName ?:string;
    photo?: File;
    stock: string;
    securite: string;
    name: string;
    description: string;
    price: string;
    rayon:string;
    categorieId: number;
    isSolde: string;
    newPrice: string;
    shopId:number;
    photo_url: string;
}

export  interface ProductLoaderData {
    products: ProductType[];
    message: string | null;
    magasinId: number;
  }