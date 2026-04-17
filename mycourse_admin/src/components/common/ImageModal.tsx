import React from "react";
import { AiOutlineClose } from "react-icons/ai";

interface ImageModalProps {
  isOpen: boolean;
  onClose: () => void;
  imageSrc: string;
  imageAlt: string;
}

const ImageModal: React.FC<ImageModalProps> = ({
  isOpen,
  onClose,
  imageSrc,
  imageAlt,
}) => {
  if (!isOpen) return null;

  const handleBackdropClick = (e: React.MouseEvent) => {
    if (e.target === e.currentTarget) {
      onClose();
    }
  };

  return (
    <div
      className="fixed inset-0 bg-black bg-opacity-75 z-[9999] flex items-center justify-center p-4"
      onClick={handleBackdropClick}
    >
      <div className="relative max-w-[90vw] max-h-[90vh] bg-white rounded-lg shadow-2xl">
        {/* Header avec bouton fermer */}
        <div className="absolute top-2 right-2 z-10">
          <button
            onClick={onClose}
            className="p-2 bg-black bg-opacity-50 hover:bg-opacity-75 rounded-full text-white transition-all duration-200"
          >
            <AiOutlineClose size={24} />
          </button>
        </div>

        {/* Image */}
        <div className="relative">
          <img
            src={imageSrc}
            alt={imageAlt}
            className="w-full h-auto max-h-[85vh] object-contain rounded-lg"
            style={{ maxWidth: "90vw" }}
          />
        </div>

        {/* Footer avec informations */}
        <div className="p-4 bg-gray-50 rounded-b-lg">
          <p className="text-sm text-gray-600 text-center">{imageAlt}</p>
        </div>
      </div>
    </div>
  );
};

export default ImageModal;
