import { useState } from "react";

interface CategorieUploadProps {
  onSubmit: (file: File) => void;
  isUploading?: boolean;
  onError?: (error: string) => void;
}

const CategorieUpload: React.FC<CategorieUploadProps> = ({
  onSubmit,
  isUploading = false,
  onError,
}) => {
  const [file, setFile] = useState<File | null>(null);
  const [dragActive, setDragActive] = useState(false);

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files && e.target.files[0]) {
      const selectedFile = e.target.files[0];
      validateAndSetFile(selectedFile);
    }
  };

  const validateAndSetFile = (file: File) => {
    const allowedTypes = [
      "text/csv",
      "application/vnd.ms-excel",
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
    ];

    const allowedExtensions = [".csv", ".xlsx", ".xls"];
    const fileExtension = file.name
      .toLowerCase()
      .substring(file.name.lastIndexOf("."));

    if (
      !allowedTypes.includes(file.type) &&
      !allowedExtensions.includes(fileExtension)
    ) {
      onError?.(
        "Format de fichier non supporté. Utilisez CSV ou Excel (.xlsx, .xls)"
      );
      return;
    }

    if (file.size > 2 * 1024 * 1024) {
      // 2MB
      onError?.("Fichier trop volumineux. Taille maximum : 2MB");
      return;
    }

    setFile(file);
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

    if (e.dataTransfer.files && e.dataTransfer.files[0]) {
      validateAndSetFile(e.dataTransfer.files[0]);
    }
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();

    if (!file) {
      onError?.("Veuillez sélectionner un fichier CSV ou Excel !");
      return;
    }

    onSubmit(file);
  };

  const getFileIcon = (fileName: string) => {
    const extension = fileName
      .toLowerCase()
      .substring(fileName.lastIndexOf("."));
    switch (extension) {
      case ".csv":
        return "📄";
      case ".xlsx":
      case ".xls":
        return "📊";
      default:
        return "📁";
    }
  };

  return (
    <form
      onSubmit={handleSubmit}
      className="max-w-[500px] mx-auto p-6 rounded-lg bg-white shadow-sm"
    >
      <div className="mb-6">
        <h3 className="text-lg font-semibold text-gray-800 mb-2">
          📤 Import de catégories
        </h3>
        <p className="text-sm text-gray-600 mb-4">
          Sélectionnez un fichier CSV ou Excel pour importer vos catégories
        </p>

        {/* Zone de drag & drop */}
        <div
          className={`border-2 border-dashed rounded-lg p-6 text-center transition-colors ${
            dragActive
              ? "border-green-400 bg-green-50"
              : "border-gray-300 hover:border-gray-400"
          }`}
          onDragEnter={handleDrag}
          onDragLeave={handleDrag}
          onDragOver={handleDrag}
          onDrop={handleDrop}
        >
          <div className="space-y-3">
            <div className="text-4xl">📁</div>
            <div className="text-sm text-gray-600">
              Glissez-déposez votre fichier ici ou
            </div>
            <label className="cursor-pointer">
              <span className="bg-green-600 hover:bg-green-700 text-white px-4 py-2 rounded-lg text-sm transition-colors">
                Parcourir les fichiers
              </span>
              <input
                type="file"
                accept=".csv,.xlsx,.xls"
                onChange={handleFileChange}
                className="hidden"
              />
            </label>
            <div className="text-xs text-gray-500">
              Formats acceptés : CSV, Excel (.xlsx, .xls) - Max 2MB
            </div>
          </div>
        </div>

        {/* Fichier sélectionné */}
        {file && (
          <div className="mt-4 p-3 bg-green-50 border border-green-200 rounded-lg">
            <div className="flex items-center space-x-3">
              <span className="text-2xl">{getFileIcon(file.name)}</span>
              <div className="flex-1">
                <div className="font-medium text-green-800">{file.name}</div>
                <div className="text-xs text-green-600">
                  {(file.size / 1024 / 1024).toFixed(2)} MB
                </div>
              </div>
              <button
                type="button"
                onClick={() => setFile(null)}
                className="text-red-500 hover:text-red-700"
              >
                ✕
              </button>
            </div>
          </div>
        )}
      </div>

      <button
        type="submit"
        disabled={!file || isUploading}
        className={`w-full p-3 rounded-lg text-white font-medium transition-colors ${
          !file || isUploading
            ? "bg-gray-400 cursor-not-allowed"
            : "bg-green-600 hover:bg-green-700"
        }`}
      >
        {isUploading ? (
          <div className="flex items-center justify-center space-x-2">
            <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white"></div>
            <span>Import en cours...</span>
          </div>
        ) : (
          "Importer les catégories"
        )}
      </button>

      <div className="mt-4 text-xs text-gray-500 text-center">
        <p>
          💡 Conseil : Téléchargez d'abord le template Excel pour voir le format
          attendu
        </p>
      </div>
    </form>
  );
};

export default CategorieUpload;
