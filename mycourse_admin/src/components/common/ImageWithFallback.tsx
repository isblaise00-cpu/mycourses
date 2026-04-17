import React, { useState } from "react";
import { BASE_URL } from "../../constants/uri";
import ImageModal from "./ImageModal";

interface ImageWithFallbackProps {
  src: string;
  alt: string;
  className?: string;
  clickable?: boolean;
  debug?: boolean;
  width?: number | string;
  height?: number | string;
  style?: React.CSSProperties;
  showClickToZoom?: boolean; // Nouvelle prop pour contrôler l'affichage du texte
}

const ImageWithFallback: React.FC<ImageWithFallbackProps> = ({
  src,
  alt,
  className,
  clickable = true,
  debug = false,
  width,
  height,
  style,
  showClickToZoom = true, // Par défaut visible
}) => {
  const [imageError, setImageError] = useState(false);
  const [imageLoading, setImageLoading] = useState(true);
  const [isModalOpen, setIsModalOpen] = useState(false);

  const handleImageError = () => {
    setImageError(true);
    setImageLoading(false);
  };

  const handleImageLoad = () => {
    setImageLoading(false);
  };

  const handleImageClick = () => {
    if (clickable && !imageError && src) {
      setIsModalOpen(true);
    }
  };

  // Construire l'URL de l'image
  const getImageUrl = () => {
    if (!src) return "";

    // Si c'est déjà une URL data complète ou HTTP, la retourner telle quelle
    if (src.startsWith("data:") || src.startsWith("http")) {
      return src;
    }

    // Si c'est du base64 brut (détecté par les signatures communes)
    if (
      src.startsWith("/9j/") ||
      src.startsWith("iVBORw0KGgo") ||
      src.startsWith("R0lGODlh") ||
      src.startsWith("UklGR")
    ) {
      // Détecter le type MIME
      let mimeType = "image/jpeg";
      if (src.startsWith("/9j/")) mimeType = "image/jpeg";
      else if (src.startsWith("iVBORw0KGgo")) mimeType = "image/png";
      else if (src.startsWith("R0lGODlh")) mimeType = "image/gif";
      else if (src.startsWith("UklGR")) mimeType = "image/webp";

      return `data:${mimeType};base64,${src}`;
    }

    let cleanPath = src;
    if (src.startsWith("uploads/images/")) {
      cleanPath = src.replace("uploads/images/", "");
    } else if (src.startsWith("/uploads/images/")) {
      cleanPath = src.replace("/uploads/images/", "");
    }

    return `${BASE_URL}/images/${cleanPath}`;
  };

  // Construire les styles inline
  const getInlineStyles = (): React.CSSProperties => {
    const inlineStyles: React.CSSProperties = {};
    
    if (width !== undefined) {
      inlineStyles.width = typeof width === 'number' ? `${width}px` : width;
    }
    
    if (height !== undefined) {
      inlineStyles.height = typeof height === 'number' ? `${height}px` : height;
    }
    
    // Fusionner avec les styles personnalisés si fournis
    return { ...inlineStyles, ...style };
  };

  // Fonction pour afficher le chemin complet dans la console
  const logImagePath = () => {
    const imageUrl = getImageUrl();
    console.log("=== DEBUG IMAGE PATH ===");
    console.log("Source originale (src):", src);
    console.log("URL complète construite:", imageUrl);
    console.log("BASE_URL:", BASE_URL);
    console.log("Dimensions:", { width, height });
    console.log("Clickable:", clickable);
    console.log("ShowClickToZoom:", showClickToZoom);
    console.log("Type d'image:", 
      src?.startsWith("data:") ? "Data URL" :
      src?.startsWith("http") ? "URL absolue" :
      src?.startsWith("/9j/") || src?.startsWith("iVBORw0KGgo") ? "Base64 brut" :
      "Chemin relatif"
    );
    console.log("======================");
  };

  // Afficher le chemin dans la console au chargement si debug est activé
  React.useEffect(() => {
    if (debug && src) {
      logImagePath();
    }
  }, [src, debug]);

  if (imageError) {
    return (
      <div
        className={`${className} flex items-center justify-center bg-gray-200 border border-gray-300`}
        style={getInlineStyles()}
      >
        <div className="text-center text-gray-500">
          <svg
            className="w-12 h-12 mx-auto mb-2"
            fill="none"
            stroke="currentColor"
            viewBox="0 0 24 24"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"
            />
          </svg>
          <p className="text-sm">Image non disponible</p>
        </div>
      </div>
    );
  }

  const inlineStyles = getInlineStyles();
  const shouldShowClickToZoom = showClickToZoom && clickable && !imageError && src;

  return (
    <>
      <div className="relative" style={inlineStyles}>
        {imageLoading && (
          <div
            className={`${className} flex items-center justify-center bg-gray-100`}
            style={inlineStyles}
          >
            <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-yellow-600"></div>
          </div>
        )}
        <img
          src={getImageUrl()}
          alt={alt}
          className={`${className} ${imageLoading ? "hidden" : ""} ${
            clickable && !imageError && src
              ? "cursor-pointer hover:opacity-90 transition-opacity duration-200"
              : ""
          }`}
          style={inlineStyles}
          onError={handleImageError}
          onLoad={handleImageLoad}
          onClick={handleImageClick}
          // Attributs HTML natifs pour width et height (bon pour le CLS)
          width={typeof width === 'number' ? width : undefined}
          height={typeof height === 'number' ? height : undefined}
        />
        
        {shouldShowClickToZoom && (
          <div className="absolute top-2 right-2 bg-black bg-opacity-50 text-white text-xs px-2 py-1 rounded">
            Cliquer pour agrandir
          </div>
        )}
        
        {/* Bouton de débogage optionnel */}
        {debug && !imageLoading && !imageError && (
          <div className="absolute bottom-2 left-2">
            <button
              onClick={logImagePath}
              className="bg-blue-500 hover:bg-blue-700 text-white text-xs px-2 py-1 rounded opacity-75 hover:opacity-100 transition-opacity"
              title="Afficher le chemin de l'image dans la console"
            >
              Debug
            </button>
          </div>
        )}
      </div>

      {/* Modal pour afficher l'image en grand */}
      {clickable && (
        <ImageModal
          isOpen={isModalOpen}
          onClose={() => setIsModalOpen(false)}
          imageSrc={getImageUrl()}
          imageAlt={alt}
        />
      )}
    </>
  );
};

export default ImageWithFallback;