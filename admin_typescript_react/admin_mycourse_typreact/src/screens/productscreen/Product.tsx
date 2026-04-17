import { useState } from "react";
import TopProduct from "../../components/product/TopProduct";
import TableProduct from "../../components/product/TableProduct";
import FormProduct from "../../components/product/FormProduct";
import { toast } from "sonner";
import {
  ProductLoaderData,
  ProductType,
} from "../../constants/productInfoType";
import axios, { AxiosError } from "axios";
import { PRODUCT_URL } from "../../constants/uri";
import { useLoaderData, useNavigate } from "react-router-dom";
import ModalRayon from "../../components/rayon/ModalRayon";
import ProductUpload from "../../components/product/ProductUpload";
import ProductModal from "../../components/product/product_modal";
import ImportResults from "../../components/product/ImportResults";
import ImportGuide from "../../components/product/ImportGuide";

interface ImportDetails {
  nombre_produits_importes?: number;
  shop_id?: number;
}

interface ImportError {
  status: number;
  message: string;
  details?: {
    rayons_manquants?: string[];
    categories_manquantes?: string[];
    produits_existants?: string[];
    shop_id?: number;
    action_requise?: string;
  };
}

export const Product = () => {
  const { products, message, magasinId } = useLoaderData() as ProductLoaderData;

  const [editingProduct, setEditingProduct] = useState<ProductType | null>(
    null
  );
  const [isLoading, setIsLoading] = useState(false);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState("");
  const [isZipModal, setIsZipModal] = useState(false);
  const [isUploading, setIsUploading] = useState(false);
  const [importResults, setImportResults] = useState<{
    isVisible: boolean;
    isSuccess: boolean;
    message: string;
    details?: ImportDetails;
    error?: ImportError;
  }>({
    isVisible: false,
    isSuccess: false,
    message: "",
  });

  const navigate = useNavigate();

  interface UploadResponse {
    success: boolean;
    message: string;
    details?: {
      rayons_manquants?: string[];
      categories_manquantes?: string[];
      produits_existants?: string[];
      nombre_produits_importes?: number;
      shop_id?: number;
      action_requise?: string;
      erreur?: string;
    };
  }

  const handleAddProduct = async (formData: FormData) => {
    try {
      const response = await axios.post(
        `${PRODUCT_URL}/addproducts`,
        formData,
        {
          headers: {
            "Content-Type": "multipart/form-data",
          },
        }
      );
      if (response.data.success) {
        if (response.status === 201) {
          toast.success("Produit créé avec succès");
          setIsModalOpen(false);
          navigate(".", { replace: true });
        }
      }
    } catch (error) {
      if (axios.isAxiosError(error)) {
        // Gérer les différents codes d'erreur
        if (error.response) {
          switch (error.response.status) {
            case 409:
              toast.warning("Produit déjà existant");
              break;
            case 400:
              toast.error("Données invalides ou manquantes");
              break;
            case 406:
              toast.error(" Veuillez renseigné des chiffres valide");
              break;
            case 422:
              toast.error("Le stock doit être supérieur au stock de sécurité");
              break;
            case 417:
              toast.error(
                "Le prix promotionnel doit être inférieur au prix normal"
              );
              navigate(0);
              setIsModalOpen(false);
              break;
            default:
              toast.error("Erreur lors de la création du produit");
          }
        }
      }
    }
  };

  const handleUpdate = async (formData: FormData) => {
    if (!editingProduct?.id) return;
    try {
      const response = await axios.put(
        `${PRODUCT_URL}/productUpdate/${editingProduct.id}`,
        formData,
        {
          headers: {
            "Content-Type": "multipart/form-data",
          },
        }
      );

      if (!response.data.success) {
        toast.error("Erreur lors de la mise à jour");
      }

      toast.success("Produit mis à jour avec succès");
      navigate(".", { replace: true });

      setEditingProduct(null);
      setIsModalOpen(false);
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error
          ? error.message
          : "Erreur lors de la mise à jour";
      toast.error(errorMessage);
      console.error("Erreur détaillée:", error);
    } finally {
      setIsLoading(false);
    }
  };

  const handleDelete = async (id: number) => {
    if (!window.confirm("Êtes-vous sûr de vouloir supprimer ce produit ?"))
      return;

    try {
      const token = localStorage.getItem("token");
      const response = await axios.delete(
        `${PRODUCT_URL}/deleteproducts/${id}`,
        {
          headers: {
            Authorization: `Bearer ${token}`,
          },
        }
      );

      if (response.status !== 200)
        throw new Error("Erreur lors de la suppression");
      navigate(".", { replace: true });
      toast.success("Suppression réussis");
    } catch (err) {
      console.error("Erreur lors de la suppression du produit:", err);
      toast.error("Erreur lors de la suppression du produit");
    }
  };

  const handleEdit = (product: ProductType) => {
    setIsModalOpen(true);
    setEditingProduct(product);
  };

  const handleOpenModal = () => {
    setIsModalOpen(true);
  };

  const handleonZipModal = () => {
    setIsZipModal(true);
  };

  const handleUploadProduct = async (file: File) => {
    setIsUploading(true);
    const formData = new FormData();
    formData.append("file", file);
    formData.append("shopId", magasinId.toString());

    const token = localStorage.getItem("token");
    if (!token) {
      navigate("/login");
      return;
    }

    try {
      const response = await axios.post<UploadResponse>(
        `${PRODUCT_URL}/upload/bulk`,
        formData,
        {
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "multipart/form-data",
          },
        }
      );

      if (response.data.success) {
        setImportResults({
          isVisible: true,
          isSuccess: true,
          message: response.data.message,
          details: response.data.details,
        });
        navigate(".", { replace: true });
      } else {
        setImportResults({
          isVisible: true,
          isSuccess: false,
          message: response.data.message,
          error: {
            status: 400,
            message: response.data.message,
            details: response.data.details,
          },
        });
      }
      setIsZipModal(false);
    } catch (error) {
      const err = error as AxiosError<UploadResponse>;

      if (err.response) {
        const errorMessage =
          err.response.data.message ||
          "Erreur lors de l'importation des produits";

        setImportResults({
          isVisible: true,
          isSuccess: false,
          message: errorMessage,
          error: {
            status: err.response.status,
            message: errorMessage,
            details: err.response.data.details,
          },
        });

        switch (err.response.status) {
          case 406:
            toast.error("Valeurs numériques invalides dans le fichier");
            break;
          case 417:
            toast.error(
              "Le prix promotionnel doit être inférieur au prix normal"
            );
            break;
          case 422:
            toast.error("Le stock doit être supérieur au stock de sécurité");
            break;
          default:
            toast.error(errorMessage);
        }
      } else if (err.request) {
        toast.error("Erreur de connexion au serveur");
        setImportResults({
          isVisible: true,
          isSuccess: false,
          message: "Erreur de connexion au serveur",
        });
      } else {
        toast.error("Une erreur inattendue s'est produite");
        setImportResults({
          isVisible: true,
          isSuccess: false,
          message: "Une erreur inattendue s'est produite",
        });
      }

      setIsZipModal(false);
    } finally {
      setIsUploading(false);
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

  const handleCloseImportResults = () => {
    setImportResults({
      isVisible: false,
      isSuccess: false,
      message: "",
    });
  };

  const filteredProduct = products?.filter((product) =>
    searchQuery
      ? product.name?.toLowerCase().includes(searchQuery.toLowerCase())
      : true
  );

  return (
    <div className="p-5">
      <TopProduct
        onOpenModal={handleOpenModal}
        onZipModal={handleonZipModal}
        onSearch={handleSearch}
      />

      {/* Import Guide with integrated template download */}
      <ImportGuide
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
          {filteredProduct.length === 0 ? (
            <div className="flex items-center justify-center pt-10">
              <p className="text-sm text-red-500 p-5">Aucun produit trouvé.</p>
            </div>
          ) : (
            <TableProduct
              products={filteredProduct}
              onEdit={handleEdit}
              onDelete={handleDelete}
            />
          )}
        </>
      )}

      {isLoading && (
        <div className="flex items-center justify-center py-4">
          <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-yellow-600"></div>
        </div>
      )}

      <ProductModal isOpen={isModalOpen} onClose={() => setIsModalOpen(false)}>
        <h4 className="text-lg font-bold">
          {editingProduct ? "Edition de produit" : "Nouveau produit"}
        </h4>
        <FormProduct
          onSubmit={editingProduct ? handleUpdate : handleAddProduct}
          initialProduct={editingProduct || undefined}
          isEditing={!!editingProduct}
        />
      </ProductModal>

      <ModalRayon isOpen={isZipModal} onClose={() => setIsZipModal(false)}>
        <h4 className="text-lg font-bold mb-4">📤 Import de produits</h4>
        <div className="mb-4 text-sm text-gray-600">
          <p>Importez vos produits via un fichier CSV ou Excel</p>
          <p className="mt-2">
            💡 Téléchargez d'abord le template pour voir le format attendu
          </p>
        </div>
        <ProductUpload
          onSubmit={handleUploadProduct}
          isUploading={isUploading}
          onError={handleUploadError}
        />
      </ModalRayon>

      {/* Import Results Modal */}
      <ImportResults
        isVisible={importResults.isVisible}
        isSuccess={importResults.isSuccess}
        message={importResults.message}
        details={importResults.details}
        error={importResults.error}
        onClose={handleCloseImportResults}
      />
    </div>
  );
};

export default Product;
