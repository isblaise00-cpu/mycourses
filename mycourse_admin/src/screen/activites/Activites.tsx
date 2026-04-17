import { useState } from "react";
import axios from "axios";
import { toast } from "sonner";
import { useLoaderData, useNavigate } from "react-router-dom";
import { SecteurTable } from "../../components/secteur/SecteurTable";
import { SecteurModal } from "../../components/secteur/SecteurModal";
import { DeleteConfirmModal } from "../../components/secteur/DeleteConfirmModal";
import { SecteurLoader, SecteurType } from "../../constants/secteurType";
import { SECTORS_URL } from "../../constants/uri";

export function Activites() {
  const { secteurs } = useLoaderData() as SecteurLoader;
  const navigate = useNavigate();

  // Debug: afficher les secteurs dans la console pour vérifier les images
  console.log("Secteurs chargés:", secteurs);

  const [loading, setLoading] = useState(false);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [isDeleteModalOpen, setIsDeleteModalOpen] = useState(false);
  const [selectedSecteur, setSelectedSecteur] = useState<SecteurType | null>(
    null
  );
  const [secteurToDelete, setSecteurToDelete] = useState<SecteurType | null>(
    null
  );

  const handleAdd = () => {
    setSelectedSecteur(null);
    setIsModalOpen(true);
  };

  const handleEdit = (secteur: SecteurType) => {
    setSelectedSecteur(secteur);
    setIsModalOpen(true);
  };

  const handleDelete = (secteur: SecteurType) => {
    setSecteurToDelete(secteur);
    setIsDeleteModalOpen(true);
  };

  const handleSubmit = async (secteurData: { name: string; photo?: File }) => {
    try {
      setLoading(true);
      const token = localStorage.getItem("token");

      // Créer un FormData pour envoyer le fichier
      const formData = new FormData();
      formData.append("name", secteurData.name);

      if (secteurData.photo) {
        formData.append("photo", secteurData.photo);
      }

      if (selectedSecteur) {
        // Modification
        const response = await axios.put(
          `${SECTORS_URL}/update/${selectedSecteur.id}`,
          formData,
          {
            headers: {
              Authorization: `Bearer ${token}`,
              "Content-Type": "multipart/form-data",
            },
          }
        );

        if (response.data.message) {
          toast.success("Secteur modifié avec succès");
          navigate(".", { replace: true });
          setIsModalOpen(false);
        }
      } else {
        // Ajout
        const response = await axios.post(`${SECTORS_URL}/add`, formData, {
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "multipart/form-data",
          },
        });

        if (response.data.message) {
          toast.success("Secteur ajouté avec succès");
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
    if (!secteurToDelete) return;

    try {
      setLoading(true);
      const token = localStorage.getItem("token");

      const response = await axios.delete(
        `${SECTORS_URL}/delete/${secteurToDelete.id}`,
        {
          headers: {
            Authorization: `Bearer ${token}`,
          },
        }
      );

      if (response.data.message) {
        toast.success("Secteur supprimé avec succès");
        navigate(".", { replace: true });
        setIsDeleteModalOpen(false);
        setSecteurToDelete(null);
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

  return (
    <div className="p-5">
      <SecteurTable
        secteurs={secteurs}
        onView={handleEdit}
        onAdd={handleAdd}
        onDelete={handleDelete}
      />

      <SecteurModal
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        onSubmit={handleSubmit}
        secteur={selectedSecteur}
        loading={loading}
      />

      <DeleteConfirmModal
        isOpen={isDeleteModalOpen}
        onClose={() => setIsDeleteModalOpen(false)}
        onConfirm={confirmDelete}
        secteur={secteurToDelete}
        loading={loading}
      />
    </div>
  );
}
