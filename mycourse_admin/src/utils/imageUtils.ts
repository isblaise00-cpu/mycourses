/**
 * Utilitaires pour la gestion des images base64
 */

/**
 * Traite les données d'image pour s'assurer qu'elles sont dans le bon format
 * @param photo - L'image à traiter (peut être base64, URL, ou null)
 * @returns L'image formatée ou undefined
 */
export const processImageData = (
  photo: string | null | undefined
): string | undefined => {
  if (!photo) return undefined;

  // Si c'est déjà une URL data complète, la retourner telle quelle
  if (photo.startsWith("data:")) {
    return photo;
  }

  // Si c'est une URL HTTP, la retourner telle quelle
  if (photo.startsWith("http")) {
    return photo;
  }

  // Si c'est du base64 brut (sans le préfixe data:), ajouter le préfixe
  if (photo && !photo.startsWith("data:") && !photo.startsWith("http")) {
    // Essayer de détecter le type d'image basé sur les premiers caractères
    let mimeType = "image/jpeg"; // par défaut

    if (photo.startsWith("/9j/")) {
      mimeType = "image/jpeg";
    } else if (photo.startsWith("iVBORw0KGgo")) {
      mimeType = "image/png";
    } else if (photo.startsWith("R0lGODlh")) {
      mimeType = "image/gif";
    } else if (photo.startsWith("UklGR")) {
      mimeType = "image/webp";
    }

    return `data:${mimeType};base64,${photo}`;
  }

  return photo;
};

/**
 * Vérifie si une chaîne est une image base64 valide
 * @param str - La chaîne à vérifier
 * @returns true si c'est une image base64 valide
 */
export const isValidBase64Image = (str: string): boolean => {
  if (!str) return false;

  // Vérifier si c'est une URL data avec le bon format
  if (str.startsWith("data:image/")) {
    return true;
  }

  // Vérifier les signatures communes d'images base64
  const base64Patterns = [
    "/9j/", // JPEG
    "iVBORw0KGgo", // PNG
    "R0lGODlh", // GIF
    "UklGR", // WebP
  ];

  return base64Patterns.some((pattern) => str.startsWith(pattern));
};

/**
 * Extrait le type MIME d'une image base64
 * @param base64String - La chaîne base64
 * @returns Le type MIME détecté
 */
export const getMimeTypeFromBase64 = (base64String: string): string => {
  if (base64String.startsWith("data:")) {
    const mimeMatch = base64String.match(/data:([^;]+);/);
    if (mimeMatch) {
      return mimeMatch[1];
    }
  }

  // Détecter basé sur les premiers caractères
  if (base64String.startsWith("/9j/")) {
    return "image/jpeg";
  } else if (base64String.startsWith("iVBORw0KGgo")) {
    return "image/png";
  } else if (base64String.startsWith("R0lGODlh")) {
    return "image/gif";
  } else if (base64String.startsWith("UklGR")) {
    return "image/webp";
  }

  return "image/jpeg"; // par défaut
};
