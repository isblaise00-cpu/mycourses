export interface OrderType {
    id: number;
    ref : string;
    total: string;
    status: string;
    delivery_adresse: string;
    code_retrait: string;
    created_at: string;
    served_at: string;
    user: {
        name: string;
        phone: string;
    };
  
    products: Array<{
        quantity: number;
        name: string;
        price: string;
        productId: number;
        orderId: number;
        photo: {
            url: string;
        };
      }>;    
}

export interface OrderLoaderData {
    orders: OrderType[];
    message: string | null;
    magasinId: number;
}