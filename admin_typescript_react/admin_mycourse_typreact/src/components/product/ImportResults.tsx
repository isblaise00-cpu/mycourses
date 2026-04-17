import React from "react";

interface ImportError {
  status: number;
  message: string;
  details?: {
    rayons_manquants?: string[];
    categories_manquantes?: string[];
    produits_existants?: string[];
    shop_id?: number;
    action_requise?: string;
  };
}

interface ImportResultsProps {
  isVisible: boolean;
  isSuccess: boolean;
  message: string;
  details?: {
    nombre_produits_importes?: number;
    shop_id?: number;
  };
  error?: ImportError;
  onClose: () => void;
}

const ImportResults: React.FC<ImportResultsProps> = ({
  isVisible,
  isSuccess,
  message,
  details,
  error,
  onClose,
}) => {
  if (!isVisible) return null;

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="bg-white rounded-lg p-6 max-w-md w-full mx-4 max-h-[80vh] overflow-y-auto">
        <div className="flex items-center justify-between mb-4">
          <h3 className="text-lg font-semibold">
            {isSuccess ? "✅ Import réussi" : "❌ Erreur d'import"}
          </h3>
          <button
            onClick={onClose}
            className="text-gray-400 hover:text-gray-600 text-xl"
          >
            ✕
          </button>
        </div>

        <div className="space-y-4">
          {/* Message principal */}
          <div
            className={`p-3 rounded-lg ${
              isSuccess
                ? "bg-green-50 border border-green-200"
                : "bg-red-50 border border-red-200"
            }`}
          >
            <p
              className={`text-sm ${
                isSuccess ? "text-green-800" : "text-red-800"
              }`}
            >
              {message}
            </p>
          </div>

          {/* Détails de succès */}
          {isSuccess && details && (
            <div className="bg-blue-50 border border-blue-200 rounded-lg p-3">
              <h4 className="font-medium text-blue-800 mb-2">
                📊 Détails de l'import
              </h4>
              <ul className="text-sm text-blue-700 space-y-1">
                {details.nombre_produits_importes && (
                  <li>
                    • {details.nombre_produits_importes} produits importés
                  </li>
                )}
                {details.shop_id && <li>• Magasin ID: {details.shop_id}</li>}
              </ul>
            </div>
          )}

          {/* Détails d'erreur */}
          {!isSuccess && error && (
            <div className="space-y-3">
              {/* Rayons manquants */}
              {error.details?.rayons_manquants &&
                error.details.rayons_manquants.length > 0 && (
                  <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-3">
                    <h4 className="font-medium text-yellow-800 mb-2">
                      🏪 Rayons manquants
                    </h4>
                    <ul className="text-sm text-yellow-700">
                      {error.details.rayons_manquants.map((rayon, index) => (
                        <li key={index}>• {rayon}</li>
                      ))}
                    </ul>
                  </div>
                )}

              {/* Catégories manquantes */}
              {error.details?.categories_manquantes &&
                error.details.categories_manquantes.length > 0 && (
                  <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-3">
                    <h4 className="font-medium text-yellow-800 mb-2">
                      📂 Catégories manquantes
                    </h4>
                    <ul className="text-sm text-yellow-700">
                      {error.details.categories_manquantes.map(
                        (categorie, index) => (
                          <li key={index}>• {categorie}</li>
                        )
                      )}
                    </ul>
                  </div>
                )}

              {/* Produits existants */}
              {error.details?.produits_existants &&
                error.details.produits_existants.length > 0 && (
                  <div className="bg-orange-50 border border-orange-200 rounded-lg p-3">
                    <h4 className="font-medium text-orange-800 mb-2">
                      ⚠️ Produits déjà existants
                    </h4>
                    <ul className="text-sm text-orange-700">
                      {error.details.produits_existants.map(
                        (produit, index) => (
                          <li key={index}>• {produit}</li>
                        )
                      )}
                    </ul>
                  </div>
                )}

              {/* Action requise */}
              {error.details?.action_requise && (
                <div className="bg-blue-50 border border-blue-200 rounded-lg p-3">
                  <h4 className="font-medium text-blue-800 mb-2">
                    💡 Action requise
                  </h4>
                  <p className="text-sm text-blue-700">
                    {error.details.action_requise}
                  </p>
                </div>
              )}
            </div>
          )}

          {/* Boutons d'action */}
          <div className="flex justify-end space-x-3 pt-4">
            {!isSuccess && error?.details?.rayons_manquants && (
              <button
                onClick={() => {
                  // Rediriger vers la page des rayons
                  window.location.href = "/rayon";
                }}
                className="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-lg text-sm"
              >
                Créer les rayons
              </button>
            )}

            {!isSuccess && error?.details?.categories_manquantes && (
              <button
                onClick={() => {
                  // Rediriger vers la page des catégories
                  window.location.href = "/categorie";
                }}
                className="bg-green-600 hover:bg-green-700 text-white px-4 py-2 rounded-lg text-sm"
              >
                Créer les catégories
              </button>
            )}

            <button
              onClick={onClose}
              className="bg-gray-600 hover:bg-gray-700 text-white px-4 py-2 rounded-lg text-sm"
            >
              Fermer
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};

export default ImportResults;
