import TopRayon from "../../components/rayon/TopRayon";
import TableRayon from "../../components/rayon/TableRayon";
import ModalRayon from "../../components/rayon/ModalRayon";
import FormRayon from "../../components/rayon/FormRayon";
import { useState } from "react";
import { useLoaderData, useNavigate } from "react-router-dom";
import { LoaderData, RayonInfoType } from "../../constants/RayonInfo";
import { RAYON_URL } from "../../constants/uri";
import axios from "axios";
import EditFormRayon from "../../components/rayon/EditForm";
import RayonUpload from "../../components/rayon/RayonUpload";
import RayonImportGuide from "../../components/rayon/RayonImportGuide";
import { toast } from "sonner";

const Rayon: React.FC = () => {
  const { rayons, message, magasinId } = useLoaderData() as LoaderData;

  const [isModalOpen, setIsModalOpen] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [msg, setMsg] = useState<string | null>(null);
  const navigate = useNavigate();
  const [isUploadModalOpen, setIsUploadModalOpen] = useState(false);
  const [isEditModalOpen, setEditModalOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState("");
  const [isUploading, setIsUploading] = useState(false);
  const [rayonToEdit, setRayonToEdit] = useState<RayonInfoType>({
    id: 0,
    name: "",
    shopId: 0,
  });

  const handleAddRayon = async (rayonData: Omit<RayonInfoType, "id">) => {
    const token = localStorage.getItem("token");
    if (!token) {
      navigate("/login"); // Redirection vers la page de connexion si pas de token
      return;
    }
    try {
      await axios.post<RayonInfoType>(`${RAYON_URL}/add`, rayonData, {
        headers: {
          Authorization: `Bearer ${token}`,
          "Content-Type": "application/json",
        },
      });
      navigate(".", { replace: true });
      setError(null);
      toast.success("Rayon créé avec succès");
      setIsModalOpen(false);
    } catch (err) {
      if (axios.isAxiosError(err)) {
        setError(
          err.response?.data?.message || "Erreur lors de l'ajout du rayon"
        );
        toast.error(
          err.response?.data?.message || "Erreur lors de l'ajout du rayon"
        );
      } else {
        setError("Une erreur inattendue est survenue");
      }
      throw err; // Propager l'erreur pour que le formulaire puisse la gérer
    }
  };

  const handleOpenModal = () => {
    setIsModalOpen(true);
  };

  const handleOpenUploadModal = () => {
    setIsUploadModalOpen(true);
  };

  const handleOpenEditModal = (rayon: RayonInfoType) => {
    setEditModalOpen(true);
    setRayonToEdit(rayon);
  };

  const handleUpdateRayon = async (data: { id: number; name: string }) => {
    const token = localStorage.getItem("token");
    if (!token) {
      navigate("/login"); // Redirection vers la page de connexion si pas de token
      return;
    }
    try {
      const response = await axios.put<RayonInfoType>(
        `${RAYON_URL}/edit/${data.id}`,
        {
          name: data.name,
        }
      );
      navigate(".", { replace: true });
      toast.success("Mis à jour réussis");
      setEditModalOpen(false);
      console.log("Rayon mis à jour avec succès:", response.data);
    } catch (error) {
      console.error("Erreur lors de la mise à jour du rayon:", error);
      toast.error("Erreur lors de la mise à jour");
    }
  };

  const handleUploadRayon = async (file: File) => {
    setIsUploading(true);
    const formData = new FormData();
    formData.append("file", file);
    formData.append("shopId", magasinId.toString());
    const token = localStorage.getItem("token");
    if (!token) {
      navigate("/login"); // Redirection vers la page de connexion si pas de token
      return;
    }
    try {
      const response = await axios.post(`${RAYON_URL}/upload`, formData, {
        headers: {
          Authorization: `Bearer ${token}`,
          "Content-Type": "multipart/form-data",
        },
      });
      setMsg(response.data.message || "Rayons importés avec succès !");
      toast.success(response.data.message || "Rayons importés avec succès !");
      navigate(".", { replace: true });
      setIsUploadModalOpen(false);
    } catch (err) {
      console.error("Erreur lors de l'importation :", err);
      toast.error("Erreur lors de l'importation !");
      setMsg("Erreur lors de l'importation du fichier !");
      console.log(msg);
    } finally {
      setIsUploading(false);
    }
  };

  const handleDeleteRayon = async (id: number) => {
    const confirmed = window.confirm(
      "En supprimant ce rayon vous supprimer ses catégories et produits associée, Êtes-vous sûre ?"
    );
    if (!confirmed) return;
    try {
      await axios.delete(`${RAYON_URL}/delete/${id}`);
      navigate(".", { replace: true });
      toast.success("Rayon supprimé avec succès");
    } catch (error) {
      console.error("Erreur lors de la suppression du rayon:", error);
      toast.error("Erreur lors de la suppression du rayon");
    }
  };

  const handleSearch = (query: string) => {
    setSearchQuery(query);
  };

  const handleTemplateDownloadStart = () => {
    toast.info("Téléchargement du template en cours...");
  };

  const handleTemplateDownloadComplete = () => {
    toast.success("Template téléchargé avec succès !");
  };

  const handleTemplateDownloadError = (error: string) => {
    toast.error(`Erreur lors du téléchargement: ${error}`);
  };

  const handleUploadError = (error: string) => {
    toast.error(error);
  };

  const filteredRayons = rayons.filter((rayon) =>
    searchQuery
      ? rayon.name?.toLowerCase().includes(searchQuery.toLowerCase())
      : true
  );

  return (
    <div className="p-5">
      <TopRayon
        onOpenModal={handleOpenModal}
        onOpenCvsModal={handleOpenUploadModal}
        onSearch={handleSearch}
      />

      {/* Import Guide with integrated template download */}
      <RayonImportGuide
        onDownloadStart={handleTemplateDownloadStart}
        onDownloadComplete={handleTemplateDownloadComplete}
        onError={handleTemplateDownloadError}
      />

      {message ? (
        <div className="flex items-center justify-center pt-10">
          <p className="text-sm text-red-500 p-5">{message}</p>
        </div>
      ) : (
        <>
          {filteredRayons.length === 0 ? (
            <div className="flex items-center justify-center pt-10">
              <p className="text-sm text-red-500 p-5">Aucun rayon trouvé.</p>
            </div>
          ) : (
            <TableRayon
              rayons={filteredRayons}
              onEdit={handleOpenEditModal}
              onDelete={handleDeleteRayon}
            />
          )}
        </>
      )}

      {isEditModalOpen && (
        <ModalRayon
          isOpen={isEditModalOpen}
          onClose={() => setEditModalOpen(false)}
        >
          <h4 className="text-lg font-bold">Edition de Rayon</h4>
          <EditFormRayon
            rayonToEdit={rayonToEdit}
            onSubmit={handleUpdateRayon}
          />
        </ModalRayon>
      )}

      <ModalRayon isOpen={isModalOpen} onClose={() => setIsModalOpen(false)}>
        <h4 className="text-lg font-bold">Nouveau Rayon</h4>
        <FormRayon onSubmit={handleAddRayon} shopId={magasinId} />
        {error && <div className="mx-6 text-xs text-red-600 ">{error}</div>}
      </ModalRayon>

      <ModalRayon
        isOpen={isUploadModalOpen}
        onClose={() => setIsUploadModalOpen(false)}
      >
        <h4 className="text-lg font-bold mb-4">📤 Import de rayons</h4>
        <div className="mb-4 text-sm text-gray-600">
          <p>Importez vos rayons via un fichier CSV ou Excel</p>
          <p className="mt-2">
            💡 Téléchargez d'abord le template pour voir le format attendu
          </p>
        </div>
        <RayonUpload
          onSubmit={handleUploadRayon}
          isUploading={isUploading}
          onError={handleUploadError}
        />
      </ModalRayon>
    </div>
  );
};

export default Rayon;
