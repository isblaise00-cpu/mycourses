import { useState } from "react";
import TopCategorie from "../../components/categorie/TopCategorie";
import TableCategorie from "../../components/categorie/TableCategorie";
import FormCategorie from "../../components/categorie/FormCategorie";
import ModalRayon from "../../components/rayon/ModalRayon";
import { CATEGORIE_URL } from "../../constants/uri";
import { FetchData } from "../../hooks/FetchData";
import axios from "axios";
import { useLoaderData, useNavigate } from "react-router-dom";
import {
  CategoryInfoType,
  LoaderCategoryData,
} from "../../constants/CategorieInfo";
import EditCategorie from "../../components/categorie/EditCategorie";
import CategorieUpload from "../../components/categorie/CategorieUpload";
import CategorieImportGuide from "../../components/categorie/CategorieImportGuide";
import { toast } from "sonner";

const Categorie = () => {
  const { categories, message, magasinId } =
    useLoaderData() as LoaderCategoryData;
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [sms, setSms] = useState<string | null>(null);
  const [error, setError] = useState("");
  const [isEditModalOpen, setEditModalOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState("");
  const [isUploadModalOpen, setIsUploadModalOpen] = useState(false);
  const [isUploading, setIsUploading] = useState(false);
  const [categoryToEdit, setCategoryToEdit] = useState<CategoryInfoType>({
    id: 0,
    name: "",
    shopId: 0,
    rayon_name: "",
    rayon_id: 0,
  });
  const navigate = useNavigate();

  const handleAddCategorie = async (
    nomCategorie: string,
    selectedRayon: string
  ) => {
    try {
      const token = localStorage.getItem("token");
      if (!token) {
        toast.error("Session expirée, veuillez vous reconnecter");
        return;
      }

      const shopData = await FetchData();

      await axios.post(
        `${CATEGORIE_URL}/addCategorie`,
        {
          shopId: shopData.id,
          name: nomCategorie,
          rayonId: selectedRayon,
        },
        {
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "application/json",
          },
        }
      );
      navigate(".", { replace: true });
      toast.success("Catégorie créée avec succès");
      setError("");
      setIsModalOpen(false);
    } catch (err) {
      if (axios.isAxiosError(err)) {
        if (err.response?.status === 409) {
          const errorMessage = "Cette catégorie existe déjà dans ce rayon.";
          setError(errorMessage);
          toast.error(errorMessage);
        } else {
          const errorMessage =
            err.response?.data?.error ||
            "Erreur lors de l'ajout de la catégorie.";
          setError(errorMessage);
          toast.error(errorMessage);
        }
      } else {
        const errorMessage =
          "Erreur inattendue lors de l'ajout de la catégorie.";
        setError(errorMessage);
        toast.error(errorMessage);
      }
      console.error("Erreur lors de l'ajout de la catégorie:", err);
    }
  };

  const handleOpenModal = () => {
    setIsModalOpen(true);
  };

  const handleOpenEditModal = (categorie: CategoryInfoType) => {
    setEditModalOpen(true);
    setCategoryToEdit(categorie);
  };

  const handleUpdateCategorie = async (data: {
    id: number;
    name: string;
    rayonId: string;
  }) => {
    console.log(data.name, data.rayonId);
    const token = localStorage.getItem("token");
    if (!token) {
      navigate("/login"); // Redirection vers la page de connexion si pas de token
      return;
    }
    try {
      const response = await axios.put<CategoryInfoType>(
        `${CATEGORIE_URL}/editeCategorie/${data.id}`,
        {
          name: data.name,
          rayon_id: data.rayonId,
        }
      );
      navigate(".", { replace: true });
      toast.success("Catégorie mis à jour");
      setEditModalOpen(false);
      console.log("categorie mis à jour avec succès:", response.data);
    } catch (error) {
      console.error("Erreur lors de la mise à jour de la categorie:", error);
      toast.error("Erreur lors de la mise à jour de la categorie");
    }
  };

  const handleOpenUploadModal = () => {
    setIsUploadModalOpen(true);
  };

  const handleUploadCategorie = async (file: File) => {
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
      const response = await axios.post(
        `${CATEGORIE_URL}/uploadCat`,
        formData,
        {
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "multipart/form-data",
          },
        }
      );
      setSms(response.data.message || "Catégories importées avec succès !");
      console.log(response.data);
      toast.success(
        response.data.message || "Catégories importées avec succès !"
      );
      console.log(sms);
      navigate(".", { replace: true });
      setIsUploadModalOpen(false);
    } catch (err) {
      console.error("Erreur lors de l'importation :", err);
      toast.error("Erreur lors de l'importation");
      setSms("Erreur lors de l'importation du fichier !");
      console.log(sms);
    } finally {
      setIsUploading(false);
    }
  };

  const handleDeleteCategories = async (id: number) => {
    const confirmed = window.confirm(
      "En supprimant ce rayon vous supprimer ses catégories et produits associée, Êtes-vous sûre ?"
    );
    if (!confirmed) return;
    try {
      await axios.delete(`${CATEGORIE_URL}/delete/${id}`);
      navigate(".", { replace: true });
    } catch (error) {
      console.error("Erreur lors de la suppression du rayon:", error);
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

  const filteredCategorie = categories.filter((categorie) =>
    searchQuery
      ? categorie.name?.toLowerCase().includes(searchQuery.toLowerCase())
      : true
  );

  return (
    <div className="p-5">
      <TopCategorie
        onOpenModal={handleOpenModal}
        onOpenCvsModal={handleOpenUploadModal}
        onSearch={handleSearch}
      />

      {/* Import Guide with integrated template download */}
      <CategorieImportGuide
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
          {filteredCategorie.length === 0 ? (
            <div className="flex items-center justify-center pt-10">
              <p className="text-sm text-red-500 p-5">
                Aucune catégorie trouvé.
              </p>
            </div>
          ) : (
            <TableCategorie
              categories={filteredCategorie}
              onEdit={handleOpenEditModal}
              onDelete={handleDeleteCategories}
            />
          )}
        </>
      )}

      {isEditModalOpen && (
        <ModalRayon
          isOpen={isEditModalOpen}
          onClose={() => setEditModalOpen(false)}
        >
          <h4 className="text-lg font-bold">Edition de Catégorie</h4>
          <EditCategorie
            onSubmit={handleUpdateCategorie}
            categoryToEdit={categoryToEdit}
          />
        </ModalRayon>
      )}

      <ModalRayon isOpen={isModalOpen} onClose={() => setIsModalOpen(false)}>
        <h4 className="text-lg font-bold">Nouvelle catégorie</h4>
        <FormCategorie onSubmit={handleAddCategorie} />
        {error && <div className="mx-6 text-xs text-red-600 ">{error}</div>}
      </ModalRayon>

      <ModalRayon
        isOpen={isUploadModalOpen}
        onClose={() => setIsUploadModalOpen(false)}
      >
        <h4 className="text-lg font-bold mb-4">📤 Import de catégories</h4>
        <div className="mb-4 text-sm text-gray-600">
          <p>Importez vos catégories via un fichier CSV ou Excel</p>
          <p className="mt-2">
            💡 Téléchargez d'abord le template pour voir le format attendu
          </p>
        </div>
        <CategorieUpload
          onSubmit={handleUploadCategorie}
          isUploading={isUploading}
          onError={handleUploadError}
        />
      </ModalRayon>
    </div>
  );
};

export default Categorie;
