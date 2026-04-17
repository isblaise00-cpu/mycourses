import { useState } from "react";
import axios from "axios";
import { toast } from "sonner";
import { useLoaderData, useNavigate } from "react-router-dom";
import { CategorieTable } from "../../components/categorie/CategorieTable";
import { CategorieModal } from "../../components/categorie/CategorieModal";
import { DeleteCategorieModal } from "../../components/categorie/DeleteCategorieModal";
import { ImportCategorieModal } from "../../components/categorie/ImportCategorieModal";
import {
  CategorieLoader,
  CategorieType,
  CategorieFormData,
} from "../../constants/categorieType";
import { CATEGORIES_URL } from "../../constants/uri";

export function Categories() {
  const { categories, hierarchie, rayons } = useLoaderData() as CategorieLoader;
  const navigate = useNavigate();

  // Debug: afficher les catégories dans la console
  console.log("Catégories chargées:", categories);
  console.log("Hiérarchie disponible:", hierarchie);
  console.log("Rayons disponibles:", rayons);

  const [loading, setLoading] = useState(false);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [isDeleteModalOpen, setIsDeleteModalOpen] = useState(false);
  const [isImportModalOpen, setIsImportModalOpen] = useState(false);
  const [selectedCategorie, setSelectedCategorie] =
    useState<CategorieType | null>(null);
  const [categorieToDelete, setCategorieToDelete] =
    useState<CategorieType | null>(null);

  const handleAdd = () => {
    if (hierarchie.length === 0) {
      toast.error(
        "Veuillez d'abord créer des secteurs et rayons avant d'ajouter des catégories."
      );
      return;
    }
    setSelectedCategorie(null);
    setIsModalOpen(true);
  };

  const handleEdit = (categorie: CategorieType) => {
    setSelectedCategorie(categorie);
    setIsModalOpen(true);
  };

  const handleDelete = (categorie: CategorieType) => {
    setCategorieToDelete(categorie);
    setIsDeleteModalOpen(true);
  };

  const handleImport = () => {
    if (rayons.length === 0) {
      toast.error(
        "Veuillez d'abord créer des rayons avant d'importer des catégories."
      );
      return;
    }
    setIsImportModalOpen(true);
  };

  const handleExportTemplate = async () => {
    try {
      setLoading(true);
      const token = localStorage.getItem("token");

      const response = await axios.get(`${CATEGORIES_URL}/template`, {
        headers: {
          Authorization: `Bearer ${token}`,
        },
        responseType: "blob",
      });

      // Créer un URL pour le blob et déclencher le téléchargement
      const url = window.URL.createObjectURL(new Blob([response.data]));
      const link = document.createElement("a");
      link.href = url;
      link.setAttribute("download", `template_categories_${Date.now()}.xlsx`);
      document.body.appendChild(link);
      link.click();
      link.remove();
      window.URL.revokeObjectURL(url);

      toast.success("Template Excel téléchargé avec succès");
    } catch (error: unknown) {
      console.error("Erreur:", error);
      toast.error("Erreur lors du téléchargement du template");
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = async (categorieData: CategorieFormData) => {
    try {
      setLoading(true);
      const token = localStorage.getItem("token");

      if (selectedCategorie) {
        // Modification
        const response = await axios.put(
          `${CATEGORIES_URL}/edit/${selectedCategorie.id}`,
          {
            name: categorieData.name,
            rayonId: categorieData.rayonId,
          },
          {
            headers: {
              Authorization: `Bearer ${token}`,
              "Content-Type": "application/json",
            },
          }
        );

        if (response.data.message) {
          toast.success("Catégorie modifiée avec succès");
          navigate(".", { replace: true });
          setIsModalOpen(false);
        }
      } else {
        // Ajout
        const response = await axios.post(
          `${CATEGORIES_URL}/add`,
          {
            name: categorieData.name,
            rayonId: categorieData.rayonId,
          },
          {
            headers: {
              Authorization: `Bearer ${token}`,
              "Content-Type": "application/json",
            },
          }
        );

        if (response.data.message) {
          toast.success("Catégorie ajoutée avec succès");
          navigate(".", { replace: true });
          setIsModalOpen(false);
        }
      }
    } catch (error: unknown) {
      console.error("Erreur:", error);
      const errorMessage =
        error && typeof error === "object" && "response" in error
          ? (error.response as { data?: { error?: string; message?: string } })
              ?.data?.error ||
            (error.response as { data?: { error?: string; message?: string } })
              ?.data?.message ||
            "Erreur lors de l'opération"
          : "Erreur lors de l'opération";
      toast.error(errorMessage);
    } finally {
      setLoading(false);
    }
  };

  const confirmDelete = async () => {
    if (!categorieToDelete) return;

    try {
      setLoading(true);
      const token = localStorage.getItem("token");

      const response = await axios.delete(
        `${CATEGORIES_URL}/delete/${categorieToDelete.id}`,
        {
          headers: {
            Authorization: `Bearer ${token}`,
          },
        }
      );

      if (response.data.message) {
        toast.success("Catégorie supprimée avec succès");
        navigate(".", { replace: true });
        setIsDeleteModalOpen(false);
        setCategorieToDelete(null);
      }
    } catch (error: unknown) {
      console.error("Erreur:", error);
      const errorMessage =
        error && typeof error === "object" && "response" in error
          ? (error.response as { data?: { error?: string; message?: string } })
              ?.data?.error ||
            (error.response as { data?: { error?: string; message?: string } })
              ?.data?.message ||
            "Erreur lors de la suppression"
          : "Erreur lors de la suppression";
      toast.error(errorMessage);
    } finally {
      setLoading(false);
    }
  };

  const handleImportSubmit = async (file: File) => {
    try {
      setLoading(true);
      const token = localStorage.getItem("token");

      const formData = new FormData();
      formData.append("file", file);
      // Note: shopId peut être nécessaire selon votre logique serveur
      // formData.append('shopId', 'your_shop_id');

      const response = await axios.post(`${CATEGORIES_URL}/upload`, formData, {
        headers: {
          Authorization: `Bearer ${token}`,
          "Content-Type": "multipart/form-data",
        },
      });

      if (response.data.message) {
        toast.success(response.data.message);
        navigate(".", { replace: true });
        setIsImportModalOpen(false);
      }
    } catch (error: unknown) {
      console.error("Erreur:", error);
      const errorMessage =
        error && typeof error === "object" && "response" in error
          ? (error.response as { data?: { message?: string } })?.data
              ?.message || "Erreur lors de l'importation"
          : "Erreur lors de l'importation";
      toast.error(errorMessage);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="p-5">
      {hierarchie.length === 0 && (
        <div className="bg-amber-50 border border-amber-200 rounded-md p-4 mb-4">
          <div className="flex">
            <div className="flex-shrink-0">
              <svg
                className="h-5 w-5 text-amber-400"
                viewBox="0 0 20 20"
                fill="currentColor"
              >
                <path
                  fillRule="evenodd"
                  d="M8.257 3.099c.765-1.36 2.722-1.36 3.486 0l5.58 9.92c.75 1.334-.213 2.98-1.742 2.98H4.42c-1.53 0-2.493-1.646-1.743-2.98l5.58-9.92zM11 13a1 1 0 11-2 0 1 1 0 012 0zm-1-8a1 1 0 00-1 1v3a1 1 0 002 0V6a1 1 0 00-1-1z"
                  clipRule="evenodd"
                />
              </svg>
            </div>
            <div className="ml-3">
              <h3 className="text-sm font-medium text-amber-800">
                Aucune hiérarchie disponible
              </h3>
              <div className="mt-2 text-sm text-amber-700">
                <p>
                  Pour créer des catégories, vous devez d'abord créer des
                  secteurs et des rayons. Rendez-vous dans les sections
                  "Activités" et "Rayons" pour les créer.
                </p>
              </div>
            </div>
          </div>
        </div>
      )}

      <CategorieTable
        categories={categories}
        onView={handleEdit}
        onAdd={handleAdd}
        onDelete={handleDelete}
        onImport={handleImport}
        onExportTemplate={handleExportTemplate}
      />

      <CategorieModal
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        onSubmit={handleSubmit}
        categorie={selectedCategorie}
        hierarchie={hierarchie}
        rayons={rayons}
        loading={loading}
      />

      <DeleteCategorieModal
        isOpen={isDeleteModalOpen}
        onClose={() => setIsDeleteModalOpen(false)}
        onConfirm={confirmDelete}
        categorie={categorieToDelete}
        loading={loading}
      />

      <ImportCategorieModal
        isOpen={isImportModalOpen}
        onClose={() => setIsImportModalOpen(false)}
        onSubmit={handleImportSubmit}
        loading={loading}
      />
    </div>
  );
}

