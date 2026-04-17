import { useState, useEffect } from "react";
import { MdClose } from "react-icons/md";
import {
  CategorieType,
  CategorieFormData,
  HierarchieItem,
  RayonHierarchie,
} from "../../constants/categorieType";

interface CategorieModalProps {
  isOpen: boolean;
  onClose: () => void;
  onSubmit: (categorieData: CategorieFormData) => void;
  categorie?: CategorieType | null;
  hierarchie: HierarchieItem[];
  rayons: RayonHierarchie[];
  loading?: boolean;
}

export const CategorieModal = ({
  isOpen,
  onClose,
  onSubmit,
  categorie,
  hierarchie,
  rayons,
  loading = false,
}: CategorieModalProps) => {
  const [formData, setFormData] = useState<CategorieFormData>({
    name: "",
    rayonId: 0,
  });
  const [selectedSecteurId, setSelectedSecteurId] = useState<number>(0);
  const [errors, setErrors] = useState<{ [key: string]: string }>({});

  useEffect(() => {
    if (isOpen) {
      if (categorie) {
        // Mode modification : utiliser les données de la catégorie existante
        const rayonData = rayons.find((r) => r.id === categorie.rayon_id);
        setFormData({
          name: categorie.name || "",
          rayonId: categorie.rayon_id || 0,
        });
        setSelectedSecteurId(rayonData?.secteur_id || 0);
      } else {
        // Mode ajout : sélectionner le premier secteur/rayon disponible par défaut
        const firstSecteur = hierarchie.length > 0 ? hierarchie[0] : null;
        const firstRayon =
          firstSecteur && firstSecteur.rayons.length > 0
            ? firstSecteur.rayons[0]
            : null;

        setFormData({
          name: "",
          rayonId: firstRayon?.id || 0,
        });
        setSelectedSecteurId(firstSecteur?.id || 0);
      }
      setErrors({});
    }
  }, [categorie, isOpen, hierarchie, rayons]);

  const validateForm = (): boolean => {
    const newErrors: { [key: string]: string } = {};

    if (!formData.name.trim()) {
      newErrors.name = "Le nom de la catégorie est requis";
    }

    if (hierarchie.length === 0) {
      newErrors.secteurId =
        "Aucun secteur disponible. Créez d'abord des secteurs et rayons.";
    } else if (!selectedSecteurId || selectedSecteurId === 0) {
      newErrors.secteurId = "Veuillez sélectionner un secteur";
    }

    if (!formData.rayonId || formData.rayonId === 0) {
      newErrors.rayonId = "Veuillez sélectionner un rayon";
    }

    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleInputChange = (
    e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>
  ) => {
    const { name, value } = e.target;

    if (name === "secteurId") {
      const secteurId = parseInt(value);
      setSelectedSecteurId(secteurId);

      // Reset le rayon quand le secteur change
      const selectedSecteur = hierarchie.find((s) => s.id === secteurId);
      const firstRayon =
        selectedSecteur && selectedSecteur.rayons.length > 0
          ? selectedSecteur.rayons[0]
          : null;

      setFormData((prev) => ({
        ...prev,
        rayonId: firstRayon?.id || 0,
      }));
    } else {
      setFormData((prev) => ({
        ...prev,
        [name]: name === "rayonId" ? parseInt(value) : value,
      }));
    }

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
      rayonId: formData.rayonId,
    });
  };

  const handleClose = () => {
    if (!loading) {
      onClose();
    }
  };

  if (!isOpen) return null;

  // Ne pas afficher le modal si la hiérarchie n'est pas encore chargée
  if (!hierarchie || hierarchie.length === 0) {
    return (
      <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
        <div className="bg-white rounded-lg p-6 w-full max-w-md mx-4">
          <div className="flex items-center justify-center">
            <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-yellow-600"></div>
            <span className="ml-3 text-gray-600">
              Chargement de la hiérarchie...
            </span>
          </div>
        </div>
      </div>
    );
  }

  const selectedSecteur = hierarchie.find((s) => s.id === selectedSecteurId);
  const availableRayons = selectedSecteur?.rayons || [];
  const selectedRayon = availableRayons.find((r) => r.id === formData.rayonId);

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="bg-white rounded-lg p-6 w-full max-w-lg mx-4">
        <div className="flex justify-between items-center mb-6">
          <h2 className="text-xl font-semibold text-gray-800">
            {categorie ? "Modifier la catégorie" : "Ajouter une catégorie"}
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
              value={selectedSecteurId}
              onChange={handleInputChange}
              disabled={loading || hierarchie.length === 0}
              className={`w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-yellow-500 focus:border-transparent disabled:bg-gray-100 ${
                errors.secteurId ? "border-red-500" : "border-gray-300"
              }`}
            >
              {hierarchie.length === 0 ? (
                <option value={0}>Aucun secteur disponible</option>
              ) : (
                <>
                  <option value={0}>Sélectionner un secteur</option>
                  {hierarchie.map((secteur) => (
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
          </div>

          {/* Sélection du rayon */}
          <div>
            <label
              htmlFor="rayonId"
              className="block text-sm font-medium text-gray-700 mb-2"
            >
              Rayon *
            </label>
            <select
              id="rayonId"
              name="rayonId"
              value={formData.rayonId}
              onChange={handleInputChange}
              disabled={
                loading || !selectedSecteurId || availableRayons.length === 0
              }
              className={`w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-yellow-500 focus:border-transparent disabled:bg-gray-100 ${
                errors.rayonId ? "border-red-500" : "border-gray-300"
              }`}
            >
              {!selectedSecteurId ? (
                <option value={0}>Sélectionnez d'abord un secteur</option>
              ) : availableRayons.length === 0 ? (
                <option value={0}>
                  Aucun rayon disponible pour ce secteur
                </option>
              ) : (
                <>
                  <option value={0}>Sélectionner un rayon</option>
                  {availableRayons.map((rayon) => (
                    <option key={rayon.id} value={rayon.id}>
                      {rayon.name}
                    </option>
                  ))}
                </>
              )}
            </select>
            {errors.rayonId && (
              <p className="text-red-500 text-xs mt-1">{errors.rayonId}</p>
            )}
            {selectedSecteurId && availableRayons.length === 0 && (
              <p className="text-amber-600 text-xs mt-1">
                ⚠️ Aucun rayon disponible pour ce secteur. Créez d'abord des
                rayons.
              </p>
            )}
          </div>

          {/* Nom de la catégorie */}
          <div>
            <label
              htmlFor="name"
              className="block text-sm font-medium text-gray-700 mb-2"
            >
              Nom de la catégorie *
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
              placeholder="Entrez le nom de la catégorie"
            />
            {errors.name && (
              <p className="text-red-500 text-xs mt-1">{errors.name}</p>
            )}
          </div>

          {/* Aperçu */}
          {selectedSecteur && selectedRayon && formData.name && (
            <div className="bg-gray-50 p-3 rounded-md">
              <h4 className="text-sm font-medium text-gray-700 mb-1">
                Aperçu :
              </h4>
              <div className="text-sm text-gray-600">
                <span className="font-medium">{formData.name}</span>
                <span className="text-gray-400"> dans </span>
                <span className="text-green-600 font-medium">
                  {selectedRayon.name}
                </span>
                <span className="text-gray-400"> (</span>
                <span className="text-blue-600 font-medium">
                  {selectedSecteur.name}
                </span>
                <span className="text-gray-400">)</span>
              </div>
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
                !formData.rayonId ||
                hierarchie.length === 0
              }
              className="px-4 py-2 bg-yellow-600 text-white rounded-md hover:bg-yellow-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors flex items-center"
            >
              {loading ? (
                <>
                  <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white mr-2"></div>
                  Enregistrement...
                </>
              ) : categorie ? (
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

