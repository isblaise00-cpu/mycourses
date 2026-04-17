import { ProductType } from "./productType";

export interface OrderType {
    id: number;
    ref: string;
    code_retrait: string;
    total: string;
    delivery_adresse: string;
    created_at: string;
    status: string;
    client_name: string;
    livreur_name?: string;
    client_phone: string;
    shop_name: string;
    shop_logo: string;
    livraison: string;
    served_at: string;
    products: ProductType[];
    total_amount: string;
  }

 