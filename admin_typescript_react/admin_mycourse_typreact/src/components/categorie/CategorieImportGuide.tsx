import React, { useState } from "react";
import { CATEGORIE_URL } from "../../constants/uri";

interface CategorieImportGuideProps {
  onDownloadStart?: () => void;
  onDownloadComplete?: () => void;
  onError?: (error: string) => void;
}

const CategorieImportGuide: React.FC<CategorieImportGuideProps> = ({
  onDownloadStart,
  onDownloadComplete,
  onError,
}) => {
  const [isExpanded, setIsExpanded] = useState(false);
  const [isDownloading, setIsDownloading] = useState(false);

  const handleDownloadTemplate = async () => {
    try {
      setIsDownloading(true);
      onDownloadStart?.();

      const token = localStorage.getItem("token");
      if (!token) {
        throw new Error("Token non trouvé");
      }

      const response = await fetch(`${CATEGORIE_URL}/template`, {
        method: "GET",
        headers: {
          Authorization: `Bearer ${token}`,
        },
      });

      if (!response.ok) {
        throw new Error("Erreur lors du téléchargement du template");
      }

      // Créer un blob et télécharger le fichier
      const blob = await response.blob();
      const url = window.URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = "template_categories.xlsx";
      document.body.appendChild(a);
      a.click();
      window.URL.revokeObjectURL(url);
      document.body.removeChild(a);

      onDownloadComplete?.();
    } catch (error) {
      console.error("Erreur téléchargement template:", error);
      onError?.(error instanceof Error ? error.message : "Erreur inconnue");
    } finally {
      setIsDownloading(false);
    }
  };

  return (
    <div className="bg-green-50 border border-green-200 rounded-lg p-4 pt-4 mb-6">
      <div
        className="flex items-center justify-between cursor-pointer"
        onClick={() => setIsExpanded(!isExpanded)}
      >
        <div className="flex items-center space-x-2">
          <span className="text-xl">📚</span>
          <h3 className="text-lg font-semibold text-green-800">
            Guide d'import des catégories
          </h3>
        </div>
        <button className="text-green-600 hover:text-green-800">
          {isExpanded ? "▼" : "▶"}
        </button>
      </div>

      {isExpanded && (
        <div className="mt-4 space-y-4 text-sm text-green-700">
          {/* Template Download Section */}
          <div className="bg-emerald-50 border border-emerald-200 rounded-lg p-4 mb-4">
            <div className="flex items-center justify-between">
              <div>
                <h4 className="font-medium text-emerald-800 mb-2">
                  📋 Template Excel pour l'import des catégories
                </h4>
                <p className="text-xs text-emerald-600 mb-3">
                  Téléchargez le modèle avec les colonnes requises et des
                  exemples
                </p>
                <ul className="text-xs text-emerald-700 space-y-1">
                  <li>• Format Excel (.xlsx) avec instructions</li>
                  <li>• Colonnes obligatoires : nom, rayon</li>
                  <li>• Exemples de catégories inclus</li>
                  <li>• Règles de validation expliquées</li>
                </ul>
              </div>
              <button
                onClick={handleDownloadTemplate}
                disabled={isDownloading}
                className={`px-4 py-2 rounded-lg font-medium transition-all duration-200 flex items-center space-x-2 ${
                  isDownloading
                    ? "bg-gray-400 cursor-not-allowed"
                    : "bg-emerald-600 hover:bg-emerald-700 text-white shadow-md hover:shadow-lg transform hover:scale-105"
                }`}
              >
                {isDownloading ? (
                  <>
                    <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white"></div>
                    <span>Téléchargement...</span>
                  </>
                ) : (
                  <>
                    <span>📥</span>
                    <span>Télécharger Template</span>
                  </>
                )}
              </button>
            </div>

            {isDownloading && (
              <div className="mt-3 p-2 bg-emerald-100 rounded-lg">
                <div className="flex items-center space-x-2 text-xs text-emerald-700">
                  <div className="animate-spin rounded-full h-3 w-3 border-b-2 border-emerald-600"></div>
                  <span>Génération du template Excel en cours...</span>
                </div>
              </div>
            )}
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <h4 className="font-medium mb-2">
                📝 Étape 1 : Remplir le template
              </h4>
              <ul className="space-y-1 text-xs">
                <li>• Utilisez la feuille "Catégories"</li>
                <li>• Remplissez les colonnes "nom" et "rayon"</li>
                <li>• Consultez la feuille "Instructions"</li>
              </ul>
            </div>

            <div>
              <h4 className="font-medium mb-2">
                📤 Étape 2 : Importer le fichier
              </h4>
              <ul className="space-y-1 text-xs">
                <li>• Cliquez sur "Importer des catégories"</li>
                <li>• Glissez-déposez votre fichier</li>
                <li>• Ou cliquez sur "Parcourir les fichiers"</li>
              </ul>
            </div>

            <div>
              <h4 className="font-medium mb-2">
                ✅ Étape 3 : Vérifier les résultats
              </h4>
              <ul className="space-y-1 text-xs">
                <li>• Consultez les résultats d'import</li>
                <li>• Les catégories existantes seront ignorées</li>
                <li>• Vos catégories apparaîtront dans la liste</li>
              </ul>
            </div>

            <div>
              <h4 className="font-medium mb-2">📊 Formats supportés</h4>
              <ul className="space-y-1 text-xs">
                <li>• Excel (.xlsx, .xls)</li>
                <li>• CSV (.csv)</li>
                <li>• Taille max : 2MB</li>
                <li>• Deux colonnes : nom, rayon</li>
              </ul>
            </div>
          </div>

          <div className="border-t border-green-300 pt-4">
            <h4 className="font-medium mb-2">⚠️ Colonnes obligatoires :</h4>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-2 text-xs">
              <div>
                <strong>nom</strong> - Nom de la catégorie (obligatoire)
              </div>
              <div>
                <strong>rayon</strong> - Nom du rayon (obligatoire)
              </div>
            </div>
          </div>

          <div className="border-t border-green-300 pt-4">
            <h4 className="font-medium mb-2">💡 Conseils :</h4>
            <ul className="space-y-1 text-xs">
              <li>• Chaque ligne représente une catégorie</li>
              <li>• Le rayon doit exister dans la base de données</li>
              <li>• Les catégories existantes seront ignorées</li>
              <li>• Les noms vides seront ignorés</li>
              <li>• Les espaces en début et fin seront supprimés</li>
            </ul>
          </div>
        </div>
      )}
    </div>
  );
};

export default CategorieImportGuide;
