import React, { useState } from "react";
import { RAYON_URL } from "../../constants/uri";

interface RayonImportGuideProps {
  onDownloadStart?: () => void;
  onDownloadComplete?: () => void;
  onError?: (error: string) => void;
}

const RayonImportGuide: React.FC<RayonImportGuideProps> = ({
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

      const response = await fetch(`${RAYON_URL}/template`, {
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
      a.download = "template_rayons.xlsx";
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
    <div className="bg-blue-50 border border-blue-200 rounded-lg p-4 pt-4 mb-6">
      <div
        className="flex items-center justify-between cursor-pointer"
        onClick={() => setIsExpanded(!isExpanded)}
      >
        <div className="flex items-center space-x-2">
          <span className="text-xl">📚</span>
          <h3 className="text-lg font-semibold text-blue-800">
            Guide d'import des rayons
          </h3>
        </div>
        <button className="text-blue-600 hover:text-blue-800">
          {isExpanded ? "▼" : "▶"}
        </button>
      </div>

      {isExpanded && (
        <div className="mt-4 space-y-4 text-sm text-blue-700">
          {/* Template Download Section */}
          <div className="bg-indigo-50 border border-indigo-200 rounded-lg p-4 mb-4">
            <div className="flex items-center justify-between">
              <div>
                <h4 className="font-medium text-indigo-800 mb-2">
                  📋 Template Excel pour l'import des rayons
                </h4>
                <p className="text-xs text-indigo-600 mb-3">
                  Téléchargez le modèle avec la colonne requise et des exemples
                </p>
                <ul className="text-xs text-indigo-700 space-y-1">
                  <li>• Format Excel (.xlsx) avec instructions</li>
                  <li>• Colonne obligatoire : nom</li>
                  <li>• Exemples de rayons inclus</li>
                  <li>• Règles de validation expliquées</li>
                </ul>
              </div>
              <button
                onClick={handleDownloadTemplate}
                disabled={isDownloading}
                className={`px-4 py-2 rounded-lg font-medium transition-all duration-200 flex items-center space-x-2 ${
                  isDownloading
                    ? "bg-gray-400 cursor-not-allowed"
                    : "bg-indigo-600 hover:bg-indigo-700 text-white shadow-md hover:shadow-lg transform hover:scale-105"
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
              <div className="mt-3 p-2 bg-indigo-100 rounded-lg">
                <div className="flex items-center space-x-2 text-xs text-indigo-700">
                  <div className="animate-spin rounded-full h-3 w-3 border-b-2 border-indigo-600"></div>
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
                <li>• Utilisez la feuille "Rayons"</li>
                <li>• Remplissez la colonne "nom"</li>
                <li>• Consultez la feuille "Instructions"</li>
              </ul>
            </div>

            <div>
              <h4 className="font-medium mb-2">
                📤 Étape 2 : Importer le fichier
              </h4>
              <ul className="space-y-1 text-xs">
                <li>• Cliquez sur "Importer des rayons"</li>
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
                <li>• Les rayons existants seront ignorés</li>
                <li>• Vos rayons apparaîtront dans la liste</li>
              </ul>
            </div>

            <div>
              <h4 className="font-medium mb-2">📊 Formats supportés</h4>
              <ul className="space-y-1 text-xs">
                <li>• Excel (.xlsx, .xls)</li>
                <li>• CSV (.csv)</li>
                <li>• Taille max : 2MB</li>
                <li>• Une colonne : nom</li>
              </ul>
            </div>
          </div>

          <div className="border-t border-blue-300 pt-4">
            <h4 className="font-medium mb-2">⚠️ Colonne obligatoire :</h4>
            <div className="grid grid-cols-1 gap-2 text-xs">
              <div>
                <strong>nom</strong> - Nom du rayon (obligatoire)
              </div>
            </div>
          </div>

          <div className="border-t border-blue-300 pt-4">
            <h4 className="font-medium mb-2">💡 Conseils :</h4>
            <ul className="space-y-1 text-xs">
              <li>• Chaque ligne représente un rayon</li>
              <li>• Les rayons existants seront ignorés</li>
              <li>• Les noms vides seront ignorés</li>
              <li>• Les espaces en début et fin seront supprimés</li>
            </ul>
          </div>
        </div>
      )}
    </div>
  );
};

export default RayonImportGuide;
