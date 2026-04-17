import { useState, useEffect } from "react";
import TopPhoto from "../../components/phototeque/topPhoto";
import BodyPhoto from "../../components/phototeque/bodyPhoto";
import Uploadform from "../../components/phototeque/uploadform";
import ModalRayon from "../../components/rayon/ModalRayon";
import { IMAGE_UPLOADER_URL } from "../../constants/uri";
import { useLoaderData, useNavigate } from "react-router-dom";
import { LoaderDataImage } from "../../constants/imagesType";

const Phototeque = () => {
  const { images, message, magasinId } = useLoaderData() as LoaderDataImage;

  const [isUploading, setIsUploading] = useState(false);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [isLoading, setIsLoading] = useState(true);
  const navigate = useNavigate();

  // Simuler un temps de chargement minimum pour une meilleure UX
  useEffect(() => {
    const timer = setTimeout(() => {
      setIsLoading(false);
    }, 500);

    return () => clearTimeout(timer);
  }, []);

  const handleSubmit = async (files: FileList) => {
    if (files.length > 10) {
      alert("Vous ne pouvez sélectionner que 10 fichiers maximum.");
      return;
    }
    setIsUploading(true);
    const formData = new FormData();

    Array.from(files).forEach((file) => {
      formData.append("image", file);
    });

    formData.append("shopId", magasinId.toString());

    try {
      const response = await fetch(`${IMAGE_UPLOADER_URL}/images`, {
        method: "POST",
        headers: {
          Accept: "application/json",
        },
        body: formData,
      });

      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.message || "Erreur d'upload");
      }
      navigate(".", { replace: true });
      alert(data.message);
      setIsModalOpen(false);
    } catch (err) {
      console.error("Erreur:", err);
      alert(err instanceof Error ? err.message : "Une erreur est survenue");
    } finally {
      setIsUploading(false);
    }
  };

  const handleOpenModal = () => {
    setIsModalOpen(true);
  };

  if (isLoading) {
    return (
      <div className="p-5">
        <TopPhoto onOpenModal={handleOpenModal} />
        <div className="flex items-center justify-center pt-20">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600"></div>
          <span className="ml-3 text-gray-600">Chargement des images...</span>
        </div>
      </div>
    );
  }

  return (
    <div className="p-5">
      <TopPhoto onOpenModal={handleOpenModal} />
      {message ? (
        <div className="flex items-center justify-center pt-10">
          <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-4 max-w-md">
            <p className="text-sm text-yellow-700">{message}</p>
          </div>
        </div>
      ) : images.length === 0 ? (
        <div className="flex items-center justify-center pt-20">
          <div className="text-center">
            <div className="text-gray-400 text-6xl mb-4">📷</div>
            <p className="text-gray-500 text-lg">Aucune image disponible</p>
            <p className="text-gray-400 text-sm mt-2">
              Commencez par uploader des images
            </p>
          </div>
        </div>
      ) : (
        <div className="mt-4">
          <div className="mb-4 text-sm text-gray-600">
            {images.length} image{images.length > 1 ? "s" : ""} trouvée
            {images.length > 1 ? "s" : ""}
          </div>
          <BodyPhoto images={images} />
        </div>
      )}
      <ModalRayon isOpen={isModalOpen} onClose={() => setIsModalOpen(false)}>
        <h4 className="text-lg font-bold">Uploader d'images</h4>
        <Uploadform onSubmit={handleSubmit} isUploading={isUploading} />
      </ModalRayon>
    </div>
  );
};

export default Phototeque;
