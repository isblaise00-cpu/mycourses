import { useState } from "react";
import axios from "axios";
import { toast } from "sonner";
import { useLoaderData, useNavigate } from "react-router-dom";
import { RayonTable } from "../../components/rayon/RayonTable";
import { RayonModal } from "../../components/rayon/RayonModal";
import { DeleteRayonModal } from "../../components/rayon/DeleteRayonModal";
import { ImportRayonModal } from "../../components/rayon/ImportRayonModal";
import { RayonType, RayonFormData } from "../../constants/rayonType";
import { SecteurType } from "../../constants/secteurType";
import { RAYONS_URL } from "../../constants/uri";

interface CombinedLoader {
  rayons: RayonType[];
  secteurs: SecteurType[];
}

export function Rayons() {
  const { rayons, secteurs } = useLoaderData() as CombinedLoader;
  const navigate = useNavigate();

  // Debug: afficher les rayons dans la console
  console.log("Rayons chargés:", rayons);
  console.log("Secteurs disponibles:", secteurs);

  const [loading, setLoading] = useState(false);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [isDeleteModalOpen, setIsDeleteModalOpen] = useState(false);
  const [isImportModalOpen, setIsImportModalOpen] = useState(false);
  const [selectedRayon, setSelectedRayon] = useState<RayonType | null>(null);
  const [rayonToDelete, setRayonToDelete] = useState<RayonType | null>(null);

  const handleAdd = () => {
    if (secteurs.length === 0) {
      toast.error(
        "Veuillez d'abord créer des secteurs avant d'ajouter des rayons."
      );
      return;
    }
    setSelectedRayon(null);
    setIsModalOpen(true);
  };

  const handleEdit = (rayon: RayonType) => {
    setSelectedRayon(rayon);
    setIsModalOpen(true);
  };

  const handleDelete = (rayon: RayonType) => {
    setRayonToDelete(rayon);
    setIsDeleteModalOpen(true);
  };

  const handleImport = () => {
    setIsImportModalOpen(true);
  };

  const handleExportTemplate = async () => {
    try {
      setLoading(true);
      const token = localStorage.getItem("token");

      const response = await axios.get(`${RAYONS_URL}/template`, {
        headers: {
          Authorization: `Bearer ${token}`,
        },
        responseType: "blob",
      });

      // Créer un URL pour le blob et déclencher le téléchargement
      const url = window.URL.createObjectURL(new Blob([response.data]));
      const link = document.createElement("a");
      link.href = url;
      link.setAttribute("download", `template_rayons_${Date.now()}.xlsx`);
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

  const handleSubmit = async (rayonData: RayonFormData) => {
    try {
      setLoading(true);
      const token = localStorage.getItem("token");

      if (selectedRayon) {
        // Modification
        const response = await axios.put(
          `${RAYONS_URL}/edit/${selectedRayon.id}`,
          {
            name: rayonData.name,
            secteurId: rayonData.secteurId,
          },
          {
            headers: {
              Authorization: `Bearer ${token}`,
              "Content-Type": "application/json",
            },
          }
        );

        if (response.data.message) {
          toast.success("Rayon modifié avec succès");
          navigate(".", { replace: true });
          setIsModalOpen(false);
        }
      } else {
        // Ajout
        const response = await axios.post(
          `${RAYONS_URL}/add`,
          {
            name: rayonData.name,
            secteurId: rayonData.secteurId,
          },
          {
            headers: {
              Authorization: `Bearer ${token}`,
              "Content-Type": "application/json",
            },
          }
        );

        if (response.data.message) {
          toast.success("Rayon ajouté avec succès");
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
    if (!rayonToDelete) return;

    try {
      setLoading(true);
      const token = localStorage.getItem("token");

      const response = await axios.delete(
        `${RAYONS_URL}/delete/${rayonToDelete.id}`,
        {
          headers: {
            Authorization: `Bearer ${token}`,
          },
        }
      );

      if (response.data.message) {
        toast.success("Rayon supprimé avec succès");
        navigate(".", { replace: true });
        setIsDeleteModalOpen(false);
        setRayonToDelete(null);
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

      const response = await axios.post(`${RAYONS_URL}/upload`, formData, {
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
      {secteurs.length === 0 && (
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
                Aucun secteur disponible
              </h3>
              <div className="mt-2 text-sm text-amber-700">
                <p>
                  Pour créer des rayons, vous devez d'abord créer au moins un
                  secteur. Rendez-vous dans la section "Activités" pour créer
                  des secteurs.
                </p>
              </div>
            </div>
          </div>
        </div>
      )}

      <RayonTable
        rayons={rayons}
        onView={handleEdit}
        onAdd={handleAdd}
        onDelete={handleDelete}
        onImport={handleImport}
        onExportTemplate={handleExportTemplate}
      />

      <RayonModal
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)} 
        onSubmit={handleSubmit}
        rayon={selectedRayon}
        secteurs={secteurs}
        loading={loading}
      />

      <DeleteRayonModal
        isOpen={isDeleteModalOpen}
        onClose={() => setIsDeleteModalOpen(false)}
        onConfirm={confirmDelete}
        rayon={rayonToDelete}
        loading={loading}
      />

      <ImportRayonModal
        isOpen={isImportModalOpen}
        onClose={() => setIsImportModalOpen(false)}
        onSubmit={handleImportSubmit}
        loading={loading}
      />
    </div>
  );
}
