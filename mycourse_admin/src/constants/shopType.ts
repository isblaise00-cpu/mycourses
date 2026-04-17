import { OrderType } from "./orderType";

export interface ShopType {
    id: number;
    store_name: string;
    total_filtered_sales: number;
    email: string;
    phone: string;
    adresse: string;
    status: string;
    name: string;
    shopId: number;
    document_photo_path : string
    profile_photo_path:string
    orders?: OrderType[];
    }

    export  interface ShopLoader {
      shops: ShopType[];
      message: string | null;
    }
    