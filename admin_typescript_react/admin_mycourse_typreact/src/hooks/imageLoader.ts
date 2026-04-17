import axios from "axios";
import { ImageInfoType, LoaderDataImage } from "../constants/imagesType";
import { IMAGE_UPLOADER_URL } from "../constants/uri";
import { FetchData } from "./FetchData";

// Fonction de fallback utilisant fetch
async function fetchImagesWithFetch(url: string, token: string): Promise<{ images: ImageInfoType[], message: string }> {
  const response = await fetch(url, {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
  });

  if (!response.ok) {
    throw new Error(`HTTP error! status: ${response.status}`);
  }

  return await response.json();
}

export async function ImageLoader(): Promise<LoaderDataImage> {
  try {
    const token = localStorage.getItem("token");

    if (!token) {
      throw new Error("Token non trouvé");
    }

    // Récupérer les données du magasin
    const shopData = await FetchData();
    const magasinId = shopData.id;

    // Timeout pour éviter les requêtes trop longues
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 15000); // 15 secondes

    try {
      const response = await axios.get<{
        images: ImageInfoType[];
        message: string;
      }>(`${IMAGE_UPLOADER_URL}/getshop/images/${magasinId}`, {
        headers: {
          Authorization: `Bearer ${token}`,
          "Content-Type": "application/json",
        },
        signal: controller.signal,
        timeout: 12000, // 12 secondes de timeout
      });

      clearTimeout(timeoutId);

      // Vérifie si `images` est vide
      if (!response.data.images || response.data.images.length === 0) {
        return {
          images: [],
          message: "Aucune image existante",
          magasinId,
        };
      }

      // Limiter le nombre d'images pour améliorer les performances
      const limitedImages = response.data.images.slice(0, 50); // Limite à 50 images

      return {
        images: limitedImages,
        magasinId,
        message: null,
      };
    } catch (error) {
      clearTimeout(timeoutId);

      if (axios.isAxiosError(error)) {
        console.error("Erreur détaillée:", {
          status: error.response?.status,
          statusText: error.response?.statusText,
          data: error.response?.data,
          message: error.message,
        });

        // Si c'est une erreur CORS, essayer avec fetch
        if (error.message.includes("Network Error") || error.code === "ERR_NETWORK") {
          console.log("Tentative avec fetch en raison d'une erreur CORS...");
          try {
            const fetchResponse = await fetchImagesWithFetch(
              `${IMAGE_UPLOADER_URL}/getshop/images/${magasinId}`,
              token
            );

            if (!fetchResponse.images || fetchResponse.images.length === 0) {
              return {
                images: [],
                message: "Aucune image existante",
                magasinId,
              };
            }

            const limitedImages = fetchResponse.images.slice(0, 50);
            return {
              images: limitedImages,
              magasinId,
              message: null,
            };
          } catch (fetchError) {
            console.error("Erreur avec fetch:", fetchError);
            throw new Error("Erreur de connexion réseau - vérifiez votre connexion");
          }
        }

        if (
          error.code === "ECONNABORTED" ||
          error.message.includes("timeout")
        ) {
          throw new Error(
            "Délai d'attente dépassé lors du chargement des images"
          );
        }
        if (error.response?.status === 401) {
          throw new Error("Session expirée, veuillez vous reconnecter");
        }
        if (error.response?.status === 404) {
          return {
            images: [],
            message: "Aucune image trouvée pour ce magasin",
            magasinId,
          };
        }
        if (error.response?.status === 403) {
          throw new Error("Accès refusé - problème de CORS");
        }
        if (error.response?.status === 0 || error.message.includes("Network Error")) {
          throw new Error("Erreur de connexion réseau - vérifiez votre connexion");
        }
        throw new Error(
          `Erreur réseau: ${error.response?.data?.message || error.message}`
        );
      }

      throw new Error("Erreur lors du chargement des images");
    }
  } catch (error) {
    console.error("Erreur dans ImageLoader:", error);

    // Retourner une structure valide même en cas d'erreur
    return {
      images: [],
      message: error instanceof Error ? error.message : "Erreur inconnue",
      magasinId: 0,
    };
  }
}
