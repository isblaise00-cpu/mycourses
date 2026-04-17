import { useState, useEffect } from "react";

interface ImageProps {
  id: number;
  name: string;
  contentType: string;
  data: string;
}

interface BodyPhotoProps {
  images: ImageProps[]; // Tableau d'images à afficher
}

const BodyPhoto: React.FC<BodyPhotoProps> = ({ images }) => {
  const [loadedImages, setLoadedImages] = useState<Set<number>>(new Set());
  const [imageErrors, setImageErrors] = useState<Set<number>>(new Set());

  const handleImageLoad = (imageId: number) => {
    setLoadedImages((prev) => new Set(prev).add(imageId));
  };

  const handleImageError = (imageId: number) => {
    setImageErrors((prev) => new Set(prev).add(imageId));
  };

  // Reset states when images prop changes
  useEffect(() => {
    setLoadedImages(new Set());
    setImageErrors(new Set());
  }, [images]);

  return (
    <div className="flex flex-wrap gap-3">
      {images.map((image) => (
        <div key={image.id} className="text-center relative">
          {!loadedImages.has(image.id) && !imageErrors.has(image.id) && (
            <div className="w-20 h-20 bg-gray-200 rounded-xl flex items-center justify-center">
              <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-gray-600"></div>
            </div>
          )}

          {imageErrors.has(image.id) ? (
            <div className="w-20 h-20 bg-red-100 rounded-xl flex items-center justify-center border border-red-300">
              <span className="text-xs text-red-500">Erreur</span>
            </div>
          ) : (
            <img
              src={`data:${image.contentType};base64,${image.data}`}
              alt={image.name}
              className={`w-20 h-20 object-cover rounded-xl border border-gray-600 py-3 ${
                loadedImages.has(image.id) ? "opacity-100" : "opacity-0"
              } transition-opacity duration-300`}
              onLoad={() => handleImageLoad(image.id)}
              onError={() => handleImageError(image.id)}
              loading="lazy"
            />
          )}

          <p className="text-xs text-gray-700 pt-3 font-bold">{image.id}</p>
        </div>
      ))}
    </div>
  );
};

export default BodyPhoto;
