import { MdWarning, MdClose } from "react-icons/md";
import { CategorieType } from "../../constants/categorieType";

interface DeleteCategorieModalProps {
  isOpen: boolean;
  onClose: () => void;
  onConfirm: () => void;
  categorie: CategorieType | null;
  loading?: boolean;
}

export const DeleteCategorieModal = ({
  isOpen,
  onClose,
  onConfirm,
  categorie,
  loading = false,
}: DeleteCategorieModalProps) => {
  if (!isOpen || !categorie) return null;

  const handleClose = () => {
    if (!loading) {
      onClose();
    }
  };

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="bg-white rounded-lg p-6 w-full max-w-md mx-4">
        <div className="flex justify-between items-start mb-4">
          <div className="flex items-center">
            <div className="bg-red-100 p-2 rounded-full mr-3">
              <MdWarning size={24} className="text-red-600" />
            </div>
            <h2 className="text-xl font-semibold text-gray-800">
              Confirmer la suppression
            </h2>
          </div>
          <button
            onClick={handleClose}
            disabled={loading}
            className="text-gray-500 hover:text-gray-700 disabled:opacity-50"
          >
            <MdClose size={24} />
          </button>
        </div>

        <div className="mb-6">
          <p className="text-gray-600 mb-3">
            Êtes-vous sûr de vouloir supprimer la catégorie{" "}
            <span className="font-semibold">"{categorie.name}"</span> ?
          </p>

          <div className="bg-gray-50 p-3 rounded-md mb-3">
            <div className="space-y-1">
              {categorie.rayon_name && (
                <p className="text-sm">
                  <span className="font-medium text-gray-700">Rayon :</span>{" "}
                  <span className="text-green-700">{categorie.rayon_name}</span>
                </p>
              )}
              {categorie.secteur_name && (
                <p className="text-sm">
                  <span className="font-medium text-gray-700">Secteur :</span>{" "}
                  <span className="text-blue-700">
                    {categorie.secteur_name}
                  </span>
                </p>
              )}
            </div>
          </div>

          <p className="text-sm text-red-600">
            Cette action est irréversible et supprimera définitivement cette
            catégorie.
          </p>
        </div>

        <div className="flex justify-end space-x-3">
          <button
            onClick={handleClose}
            disabled={loading}
            className="px-4 py-2 text-gray-700 bg-gray-200 rounded-md hover:bg-gray-300 disabled:opacity-50 transition-colors"
          >
            Annuler
          </button>
          <button
            onClick={onConfirm}
            disabled={loading}
            className="px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors flex items-center"
          >
            {loading ? (
              <>
                <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white mr-2"></div>
                Suppression...
              </>
            ) : (
              "Supprimer"
            )}
          </button>
        </div>
      </div>
    </div>
  );
};

