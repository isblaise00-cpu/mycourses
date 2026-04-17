import { useState, useEffect } from "react";
import { MdClose, MdCloudUpload } from "react-icons/md";
import { SecteurType } from "../../constants/secteurType";
import { BASE_URL } from "../../constants/uri";

interface SecteurModalProps {
  isOpen: boolean;
  onClose: () => void;
  onSubmit: (secteurData: { name: string; photo?: File }) => void;
  secteur?: SecteurType | null;
  loading?: boolean;
}

export const SecteurModal = ({
  isOpen,
  onClose,
  onSubmit,
  secteur,
  loading = false,
}: SecteurModalProps) => {
  const [formData, setFormData] = useState({
    name: "",
    photo: null as File | null,
  });
  const [imagePreview, setImagePreview] = useState<string>("");

  useEffect(() => {
    if (secteur) {
      setFormData({
        name: secteur.name || "",
        photo: null,
      });
      // Pour l'aperçu, utiliser l'image existante avec la bonne URL
      if (secteur.image_path) {
        setImagePreview(
          `${BASE_URL}/images/${secteur.image_path.replace(
            "uploads/images/",
            ""
          )}`
        );
      } else {
        setImagePreview("");
      }
    } else {
      setFormData({
        name: "",
        photo: null,
      });
      setImagePreview("");
    }
  }, [secteur, isOpen]);

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const { name, value } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]: value,
    }));
  };

  const handleImageChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      // Créer un aperçu pour l'affichage
      const reader = new FileReader();
      reader.onload = () => {
        const result = reader.result as string;
        setImagePreview(result);
      };
      reader.readAsDataURL(file);

      // Stocker le fichier directement
      setFormData((prev) => ({
        ...prev,
        photo: file,
      }));
    }
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!formData.name.trim()) return;

    onSubmit({
      name: formData.name.trim(),
      photo: formData.photo || undefined,
    });
  };

  const handleClose = () => {
    if (!loading) {
      onClose();
    }
  };

  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="bg-white rounded-lg p-6 w-full max-w-md mx-4">
        <div className="flex justify-between items-center mb-6">
          <h2 className="text-xl font-semibold text-gray-800">
            {secteur ? "Modifier le secteur" : "Ajouter un secteur"}
          </h2>
          <button
            onClick={handleClose}
            disabled={loading}
            className="text-gray-500 hover:text-gray-700 disabled:opacity-50"
          >
            <MdClose size={24} />
          </button>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label
              htmlFor="name"
              className="block text-sm font-medium text-gray-700 mb-2"
            >
              Nom du secteur *
            </label>
            <input
              type="text"
              id="name"
              name="name"
              value={formData.name}
              onChange={handleInputChange}
              disabled={loading}
              className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-yellow-500 focus:border-transparent disabled:bg-gray-100"
              placeholder="Entrez le nom du secteur"
              required
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Photo du secteur
            </label>

            {imagePreview && (
              <div className="mb-4">
                <img
                  src={imagePreview}
                  alt="Aperçu"
                  className="w-32 h-32 object-cover rounded-lg border-2 border-gray-200"
                />
              </div>
            )}

            <div className="border-2 border-dashed border-gray-300 rounded-lg p-4">
              <input
                type="file"
                id="photo"
                accept="image/*"
                onChange={handleImageChange}
                disabled={loading}
                className="hidden"
              />
              <label
                htmlFor="photo"
                className="flex flex-col items-center justify-center cursor-pointer hover:bg-gray-50 p-4 rounded-lg transition-colors"
              >
                <MdCloudUpload size={48} className="text-gray-400 mb-2" />
                <span className="text-sm text-gray-600">
                  Cliquez pour sélectionner une image
                </span>
                <span className="text-xs text-gray-400 mt-1">
                  PNG, JPG, JPEG jusqu'à 5MB
                </span>
              </label>
            </div>
          </div>

          <div className="flex justify-end space-x-3 pt-4">
            <button
              type="button"
              onClick={handleClose}
              disabled={loading}
              className="px-4 py-2 text-gray-700 bg-gray-200 rounded-md hover:bg-gray-300 disabled:opacity-50 transition-colors"
            >
              Annuler
            </button>
            <button
              type="submit"
              disabled={loading || !formData.name.trim()}
              className="px-4 py-2 bg-yellow-600 text-white rounded-md hover:bg-yellow-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors flex items-center"
            >
              {loading ? (
                <>
                  <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white mr-2"></div>
                  Enregistrement...
                </>
              ) : secteur ? (
                "Modifier"
              ) : (
                "Ajouter"
              )}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};
