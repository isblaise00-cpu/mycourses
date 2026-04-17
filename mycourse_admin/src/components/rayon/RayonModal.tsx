import { useState, useEffect } from "react";
import { MdClose } from "react-icons/md";
import { RayonType, RayonFormData } from "../../constants/rayonType";
import { SecteurType } from "../../constants/secteurType";

interface RayonModalProps {
  isOpen: boolean;
  onClose: () => void;
  onSubmit: (rayonData: RayonFormData) => void;
  rayon?: RayonType | null;
  secteurs: SecteurType[];
  loading?: boolean;
}

export const  RayonModal = ({
  isOpen,
  onClose,
  onSubmit,
  rayon,
  secteurs,
  loading = false,
}: RayonModalProps) => {
  const [formData, setFormData] = useState<RayonFormData>({
    name: "",
    secteurId: 0,
  });
  const [errors, setErrors] = useState<{ [key: string]: string }>({});

  useEffect(() => {
    if (isOpen) {
      if (rayon) {
        // Mode modification : utiliser les données du rayon existant
        setFormData({
          name: rayon.name || "",
          secteurId: rayon.secteur_id || 0,
        });
      } else {
        // Mode ajout : sélectionner le premier secteur disponible par défaut
        setFormData({
          name: "",
          secteurId: secteurs && secteurs.length > 0 ? secteurs[0].id : 0,
        });
      }
      setErrors({});
    }
  }, [rayon, isOpen, secteurs]);

  const validateForm = (): boolean => {
    const newErrors: { [key: string]: string } = {};

    if (!formData.name.trim()) {
      newErrors.name = "Le nom du rayon est requis";
    }

    if (secteurs.length === 0) {
      newErrors.secteurId =
        "Aucun secteur disponible. Créez d'abord des secteurs.";
    } else if (!formData.secteurId || formData.secteurId === 0) {
      newErrors.secteurId = "Veuillez sélectionner un secteur";
    }

    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleInputChange = (
    e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>
  ) => {
    const { name, value } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]: name === "secteurId" ? parseInt(value) : value,
    }));

    // Effacer l'erreur du champ modifié
    if (errors[name]) {
      setErrors((prev) => ({
        ...prev,
        [name]: "",
      }));
    }
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();

    if (!validateForm()) {
      return;
    }

    onSubmit({
      name: formData.name.trim(),
      secteurId: formData.secteurId,
    });
  };

  const handleClose = () => {
    if (!loading) {
      onClose();
    }
  };

  if (!isOpen) return null;

  // Ne pas afficher le modal si les secteurs ne sont pas encore chargés
  if (!secteurs || secteurs.length === 0) {
    return (
      <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
        <div className="bg-white rounded-lg p-6 w-full max-w-md mx-4">
          <div className="flex items-center justify-center">
            <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-yellow-600"></div>
            <span className="ml-3 text-gray-600">
              Chargement des secteurs...
            </span>
          </div>
        </div>
      </div>
    );
  }

  const selectedSecteur = secteurs.find((s) => s.id === formData.secteurId);

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="bg-white rounded-lg p-6 w-full max-w-md mx-4">
        <div className="flex justify-between items-center mb-6">
          <h2 className="text-xl font-semibold text-gray-800">
            {rayon ? "Modifier le rayon" : "Ajouter un rayon"}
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
          {/* Sélection du secteur */}
          <div>
            <label
              htmlFor="secteurId"
              className="block text-sm font-medium text-gray-700 mb-2"
            >
              Secteur *
            </label>
            <select
              id="secteurId"
              name="secteurId"
              value={formData.secteurId}
              onChange={handleInputChange}
              disabled={loading || secteurs.length === 0}
              className={`w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-yellow-500 focus:border-transparent disabled:bg-gray-100 ${
                errors.secteurId ? "border-red-500" : "border-gray-300"
              }`}
            >
              {secteurs.length === 0 ? (
                <option value={0}>Aucun secteur disponible</option>
              ) : (
                <>
                  <option value={0}>Sélectionner un secteur</option>
                  {secteurs.map((secteur) => (
                    <option key={secteur.id} value={secteur.id}>
                      {secteur.name}
                    </option>
                  ))}
                </>
              )}
            </select>
            {errors.secteurId && (
              <p className="text-red-500 text-xs mt-1">{errors.secteurId}</p>
            )}
            {secteurs.length === 0 && (
              <p className="text-amber-600 text-xs mt-1">
                ⚠️ Aucun secteur disponible. Veuillez d'abord créer des
                secteurs.
              </p>
            )}
          </div>

          {/* Nom du rayon */}
          <div>
            <label
              htmlFor="name"
              className="block text-sm font-medium text-gray-700 mb-2"
            >
              Nom du rayon *
            </label>
            <input
              type="text"
              id="name"
              name="name"
              value={formData.name}
              onChange={handleInputChange}
              disabled={loading}
              className={`w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-yellow-500 focus:border-transparent disabled:bg-gray-100 ${
                errors.name ? "border-red-500" : "border-gray-300"
              }`}
              placeholder="Entrez le nom du rayon"
            />
            {errors.name && (
              <p className="text-red-500 text-xs mt-1">{errors.name}</p>
            )}
          </div>

          {/* Aperçu */}
          {selectedSecteur && formData.name && (
            <div className="bg-gray-50 p-3 rounded-md">
              <h4 className="text-sm font-medium text-gray-700 mb-1">
                Aperçu :
              </h4>
              <p className="text-sm text-gray-600">
                <span className="font-medium">{formData.name}</span> dans le
                secteur{" "}
                <span className="text-blue-600 font-medium">
                  {selectedSecteur.name}
                </span>
              </p>
            </div>
          )}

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
              disabled={
                loading ||
                !formData.name.trim() ||
                !formData.secteurId ||
                secteurs.length === 0
              }
              className="px-4 py-2 bg-yellow-600 text-white rounded-md hover:bg-yellow-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors flex items-center"
            >
              {loading ? (
                <>
                  <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white mr-2"></div>
                  Enregistrement...
                </>
              ) : rayon ? (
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
