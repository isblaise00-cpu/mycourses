import { useState } from "react";
import { MdClose, MdCloudUpload, MdInfo } from "react-icons/md";

interface ImportCategorieModalProps {
  isOpen: boolean;
  onClose: () => void;
  onSubmit: (file: File) => void;
  loading?: boolean;
}

export const ImportCategorieModal = ({
  isOpen,
  onClose,
  onSubmit,
  loading = false,
}: ImportCategorieModalProps) => {
  const [selectedFile, setSelectedFile] = useState<File | null>(null);
  const [dragActive, setDragActive] = useState(false);

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      setSelectedFile(file);
    }
  };

  const handleDrag = (e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    if (e.type === "dragenter" || e.type === "dragover") {
      setDragActive(true);
    } else if (e.type === "dragleave") {
      setDragActive(false);
    }
  };

  const handleDrop = (e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    setDragActive(false);

    const file = e.dataTransfer.files[0];
    if (
      file &&
      (file.type === "text/csv" ||
        file.type === "application/vnd.ms-excel" ||
        file.type ===
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
    ) {
      setSelectedFile(file);
    }
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (selectedFile) {
      onSubmit(selectedFile);
    }
  };

  const handleClose = () => {
    if (!loading) {
      setSelectedFile(null);
      onClose();
    }
  };

  const isValidFile =
    selectedFile &&
    (selectedFile.type === "text/csv" ||
      selectedFile.type === "application/vnd.ms-excel" ||
      selectedFile.type ===
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");

  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="bg-white rounded-lg p-6 w-full max-w-lg mx-4">
        <div className="flex justify-between items-center mb-6">
          <h2 className="text-xl font-semibold text-gray-800">
            Importer des catégories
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
          {/* Zone de drop */}
          <div
            className={`border-2 border-dashed rounded-lg p-6 text-center transition-colors ${
              dragActive
                ? "border-yellow-500 bg-yellow-50"
                : "border-gray-300 hover:border-gray-400"
            }`}
            onDragEnter={handleDrag}
            onDragLeave={handleDrag}
            onDragOver={handleDrag}
            onDrop={handleDrop}
          >
            <input
              type="file"
              id="file-upload"
              accept=".csv,.xlsx,.xls"
              onChange={handleFileChange}
              disabled={loading}
              className="hidden"
            />

            {selectedFile ? (
              <div className="space-y-2">
                <div className="text-green-600">
                  <MdCloudUpload size={48} className="mx-auto" />
                </div>
                <p className="text-sm font-medium text-gray-900">
                  {selectedFile.name}
                </p>
                <p className="text-xs text-gray-500">
                  {(selectedFile.size / 1024).toFixed(1)} KB
                </p>
                <button
                  type="button"
                  onClick={() => setSelectedFile(null)}
                  className="text-sm text-red-600 hover:text-red-800"
                >
                  Supprimer
                </button>
              </div>
            ) : (
              <div className="space-y-2">
                <div className="text-gray-400">
                  <MdCloudUpload size={48} className="mx-auto" />
                </div>
                <div>
                  <label
                    htmlFor="file-upload"
                    className="cursor-pointer text-yellow-600 hover:text-yellow-800 font-medium"
                  >
                    Cliquez pour sélectionner
                  </label>
                  <span className="text-gray-600"> ou glissez-déposez</span>
                </div>
                <p className="text-xs text-gray-500">
                  Fichiers CSV ou Excel (.csv, .xlsx, .xls) - Max 2MB
                </p>
              </div>
            )}
          </div>

          {/* Informations sur le format */}
          <div className="bg-blue-50 border border-blue-200 rounded-md p-4">
            <div className="flex items-start">
              <MdInfo className="text-blue-600 mt-0.5 mr-2" size={16} />
              <div className="text-sm">
                <h4 className="font-medium text-blue-900 mb-1">
                  Format requis :
                </h4>
                <ul className="text-blue-800 space-y-1">
                  <li>
                    • Colonne{" "}
                    <code className="bg-blue-100 px-1 rounded">nom</code> : Nom
                    de la catégorie (obligatoire)
                  </li>
                  <li>
                    • Colonne{" "}
                    <code className="bg-blue-100 px-1 rounded">rayon</code> :
                    Nom du rayon (obligatoire)
                  </li>
                  <li>• Une catégorie par ligne</li>
                  <li>• Les rayons doivent exister en base</li>
                  <li>• Les doublons seront ignorés</li>
                </ul>
              </div>
            </div>
          </div>

          {/* Exemple de format */}
          <div className="bg-gray-50 border border-gray-200 rounded-md p-4">
            <h4 className="text-sm font-medium text-gray-700 mb-2">
              Exemple de fichier CSV :
            </h4>
            <div className="bg-white border rounded p-2 font-mono text-xs">
              <div>nom,rayon</div>
              <div>Chemises,Mode</div>
              <div>Pantalons,Mode</div>
              <div>Ordinateurs,Électronique</div>
              <div>Téléphones,Électronique</div>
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
              disabled={loading || !isValidFile}
              className="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors flex items-center"
            >
              {loading ? (
                <>
                  <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white mr-2"></div>
                  Importation...
                </>
              ) : (
                "Importer"
              )}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

