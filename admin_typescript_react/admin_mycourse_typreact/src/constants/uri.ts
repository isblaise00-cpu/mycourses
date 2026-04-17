export const BASE_URL = import.meta.env.VITE_API_URL;

// Construction des URLs avec un seul slash
export const AUTH_URL = `${BASE_URL}/api/shops`;
export const RAYON_URL = `${BASE_URL}/api/rayon`;
export const CATEGORIE_URL = `${BASE_URL}/api/categories`;
export const PRODUCT_URL = `${BASE_URL}/api/product`;
export const IMAGE_UPLOADER_URL = `${BASE_URL}/api/uploader`;
export const ORDER_URL = `${BASE_URL}/api/order`;
