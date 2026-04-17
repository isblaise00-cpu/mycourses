import { useEffect, useState } from "react";
import { MdClose, MdAdminPanelSettings, MdPerson } from "react-icons/md";

interface userformdata {
  name: string;
  role: string;
}

interface userType {
  name: string;
  role: string;
}

interface UserModalProps {
  isOpen: boolean;
  onClose: () => void;
  onSubmit: (userData: userformdata) => void;
  user?: userType | null;
  loading?: boolean;
}

const UserModal = ({
  isOpen,
  onClose,
  onSubmit,
  user,
  loading = false,
}: UserModalProps) => {
  const [formData, setFormData] = useState<userformdata>({
    name: "",
    role: "",
  });

  useEffect(() => {
    if (isOpen && user) {
      setFormData({
        name: user.name || "",
        role: user.role || "",
      });
    }
  }, [user, isOpen]);

  const handleRoleSelect = (role: string) => {
    setFormData((prev) => ({
      ...prev,
      role: role,
    }));
  };

  const handleSubmit = () => {
    if (formData.role) {
      onSubmit({
        name: formData.name.trim(),
        role: formData.role,
      });
    }
  };

  const handleClose = () => {
    if (!loading) {
      onClose();
    }
  };

  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 bg-black bg-opacity-60 flex items-center justify-center z-50 p-4">
      <div className="bg-white rounded-2xl shadow-2xl w-full max-w-lg transform transition-all">
        {/* Header */}
        <div className="bg-gradient-to-r from-yellow-500 to-yellow-600 px-6 py-5 rounded-t-2xl">
          <div className="flex justify-between items-center">
            <div>
              <h2 className="text-2xl font-bold text-white">
                Gestion des Rôles
              </h2>
              <p className="text-yellow-50 text-sm mt-1">
                Modifier les permissions utilisateur
              </p>
            </div>
            <button
              onClick={handleClose}
              disabled={loading}
              className="text-white hover:bg-white hover:bg-opacity-20 rounded-full p-2 transition-all disabled:opacity-50"
            >
              <MdClose size={24} />
            </button>
          </div>
        </div>

        <div className="p-6">
          {/* User Info */}
          <div className="bg-gray-50 rounded-xl p-4 mb-6">
            <label className="text-xs font-semibold text-gray-500 uppercase tracking-wide mb-1 block">
              Utilisateur
            </label>
            <p className="text-lg font-semibold text-gray-800">
              {formData.name || "Nom de l'utilisateur"}
            </p>
          </div>

          {/* Role Selection */}
          <div className="space-y-3 mb-8">
            <label className="block text-sm font-semibold text-gray-700 mb-3">
              Sélectionner un rôle
            </label>

            {/* Admin Role Card */}
            <div
              onClick={() => !loading && handleRoleSelect("admin")}
              className={`relative cursor-pointer rounded-xl border-2 p-5 transition-all duration-200 ${
                formData.role === "admin"
                  ? "border-yellow-500 bg-yellow-50 shadow-md"
                  : "border-gray-200 bg-white hover:border-yellow-300 hover:shadow-sm"
              } ${loading ? "opacity-50 cursor-not-allowed" : ""}`}
            >
              <div className="flex items-start space-x-4">
                <div
                  className={`p-3 rounded-lg ${
                    formData.role === "admin"
                      ? "bg-yellow-500 text-white"
                      : "bg-gray-100 text-gray-600"
                  }`}
                >
                  <MdAdminPanelSettings size={28} />
                </div>
                <div className="flex-1">
                  <div className="flex items-center justify-between">
                    <h3 className="text-lg font-semibold text-gray-800">
                      Administrateur
                    </h3>
                    {formData.role === "admin" && (
                      <div className="flex items-center space-x-1 bg-yellow-500 text-white text-xs font-semibold px-3 py-1 rounded-full">
                        <span>Sélectionné</span>
                      </div>
                    )}
                  </div>
                  <p className="text-sm text-gray-600 mt-1">
                    Accès complet à toutes les fonctionnalités et paramètres du
                    système sauf la création de d'autre Administrateur
                  </p>
                  <div className="mt-2 flex flex-wrap gap-2">
                    <span className="text-xs bg-yellow-100 text-yellow-800 px-2 py-1 rounded">
                      Gestion des partenaires et livreurs
                    </span>
                    <span className="text-xs bg-yellow-100 text-yellow-800 px-2 py-1 rounded">
                      Configuration des rayons, catégories et activités
                    </span>
                    <span className="text-xs bg-yellow-100 text-yellow-800 px-2 py-1 rounded">
                      Gérer les paiements
                    </span>
                  </div>
                </div>
              </div>
              {formData.role === "admin" && (
                <div className="absolute top-3 right-3">
                  <div className="w-5 h-5 bg-yellow-500 rounded-full flex items-center justify-center">
                    <svg
                      className="w-3 h-3 text-white"
                      fill="currentColor"
                      viewBox="0 0 20 20"
                    >
                      <path
                        fillRule="evenodd"
                        d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z"
                        clipRule="evenodd"
                      />
                    </svg>
                  </div>
                </div>
              )}
            </div>

            {/* User Role Card */}
            <div
              onClick={() => !loading && handleRoleSelect("utilisateur")|| ""}
              className={`relative cursor-pointer rounded-xl border-2 p-5 transition-all duration-200 ${
                formData.role === "utilisateur"
                  ? "border-yellow-500 bg-yellow-50 shadow-md"
                  : "border-gray-200 bg-white hover:border-yellow-300 hover:shadow-sm"
              } ${loading ? "opacity-50 cursor-not-allowed" : ""}`}
            >
              <div className="flex items-start space-x-4">
                <div
                  className={`p-3 rounded-lg ${
                    formData.role === "utilisateur"
                      ? "bg-yellow-500 text-white"
                      : "bg-gray-100 text-gray-600"
                  }`}
                >
                  <MdPerson size={28} />
                </div>
                <div className="flex-1">
                  <div className="flex items-center justify-between">
                    <h3 className="text-lg font-semibold text-gray-800">
                      Utilisateur Standard
                    </h3>
                    {formData.role === "utilisateur" && (
                      <div className="flex items-center space-x-1 bg-yellow-500 text-white text-xs font-semibold px-3 py-1 rounded-full">
                        <span>Sélectionné</span>
                      </div>
                    )}
                  </div>
                  <p className="text-sm text-gray-600 mt-1">
                    Accès limité aux fonctionnalités de base du système
                  </p>
                  <div className="mt-2 flex flex-wrap gap-2">
                    <span className="text-xs bg-blue-100 text-blue-800 px-2 py-1 rounded">
                      Aucun accès à cette platforme
                    </span>
                  
                  </div>
                </div>
              </div>
              {formData.role === "utilisateur" && (
                <div className="absolute top-3 right-3">
                  <div className="w-5 h-5 bg-yellow-500 rounded-full flex items-center justify-center">
                    <svg
                      className="w-3 h-3 text-white"
                      fill="currentColor"
                      viewBox="0 0 20 20"
                    >
                      <path
                        fillRule="evenodd"
                        d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z"
                        clipRule="evenodd"
                      />
                    </svg>
                  </div>
                </div>
              )}
            </div>
          </div>

          {/* Action Buttons */}
          <div className="flex gap-3">
            <button
              onClick={handleClose}
              disabled={loading}
              className="flex-1 px-6 py-3 text-gray-700 bg-gray-100 rounded-xl hover:bg-gray-200 disabled:opacity-50 transition-all font-medium"
            >
              Annuler
            </button>
            <button
              onClick={handleSubmit}
              disabled={loading || !formData.role}
              className="flex-1 px-6 py-3 bg-gradient-to-r from-yellow-500 to-yellow-600 text-white rounded-xl hover:from-yellow-600 hover:to-yellow-700 disabled:opacity-50 disabled:cursor-not-allowed transition-all font-medium shadow-lg hover:shadow-xl flex items-center justify-center"
            >
              {loading ? (
                <>
                  <div className="animate-spin rounded-full h-5 w-5 border-2 border-white border-t-transparent mr-2"></div>
                  Enregistrement...
                </>
              ) : (
                "Enregistrer"
              )}
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};

export default UserModal;