import { useState } from "react";
import axios from "axios";
import { ShopTable } from "../../components/shop/ShopTable";
import { AUTH_URL, SEND_EMAIL_URL } from "../../constants/uri";
import Modal from "../../components/shop/Modal";
import ImageWithFallback from "../../components/common/ImageWithFallback";
import { ShopLoader, ShopType } from "../../constants/shopType";
import { toast } from "sonner";
import { useLoaderData, useNavigate } from "react-router-dom";

export function Shop() {
  const { shops } = useLoaderData() as ShopLoader;

  const [loading, setLoading] = useState(false);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [viewshop, setViewshop] = useState<ShopType | null>(null);
  const navigate = useNavigate();

  type SendEmailParams = {
    to: string;
    subject: string;
    message: string;
  };

  const handleEdit = (shop: ShopType) => {
    setIsModalOpen(true);
    setViewshop(shop);
    console.log(shop); 
    console.log("viewshop", viewshop);
  };

  const sendEmail = async ({ to, subject, message }: SendEmailParams) => {
    const url = `${SEND_EMAIL_URL}/send/email`;

    const emailData = {
      to,
      subject,
      message,
    };

    try {
      const response = await axios.post(url, emailData, {
        headers: {
          "Content-Type": "application/json",
        },
      });

      if (response.status === 200) {
        console.log("Email envoyé avec succès!");
        console.log("Message ID:", response.data.messageId);
      } else {
        console.error(`Erreur lors de l'envoi de l'email: ${response.status}`);
      }
    } catch (error) {
      console.error("Erreur:", error);
    }
  };

  const updateStatus = async (status: string) => {
    try {
      setLoading(true);

      const response = await axios.patch(
        `${AUTH_URL}/shops/${viewshop?.id}/status`,
        { status },
        {
          headers: {
            Authorization: `Bearer ${localStorage.getItem("token")}`,
          },
        }
      );

      if (response.data.success) {
        toast.success("Statut du magasin mis à jour");
        await sendEmail({
          to: viewshop?.email || "",
          subject: "MISE A JOUR DU STATUT DE VOTRE COMPTE",
          message: `Bonjour ${viewshop?.name}, ${
            status === "verifier"
              ? "Félicitations ! Votre compte supermarché a été validé avec succès. Vous pouvez désormais accéder à toutes les fonctionnalités de notre plateforme pour gérer vos produits, commandes et bien plus encore. Nous sommes ravis de vous compter parmi nos partenaires. Si vous avez des questions ou besoin d'assistance, n'hésitez pas à nous contacter. Cordialement, L'équipe de MYCOURSES"
              : "Nous vous informons que votre compte supermarché a été suspendu Veuillez nous contacter dès que possible pour clarifier cette situation ou régulariser votre compte. Nous restons disponibles pour toute assistance nécessaire. Cordialement, L'équipe de MYCOURSES"
          }`,
        });
        navigate(".", { replace: true });
        setIsModalOpen(false);
      }
    } catch (error: unknown) {
      console.error("Erreur:", error);
      const errorMessage =
        error && typeof error === "object" && "response" in error
          ? (error.response as { data?: { message?: string } })?.data?.message
          : "Erreur lors de la mise à jour du statut";
      toast.error(errorMessage);
      setIsModalOpen(false);
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    await updateStatus("verifier");
  };

  if (loading) return <p>Chargement...</p>;

  return (
    <div className="p-5">
      <ShopTable shops={shops} onView={handleEdit} />
      <Modal isOpen={isModalOpen} onClose={() => setIsModalOpen(false)}>
        <h4 className="text-lg font-bold mb-6">Information du supermarcher</h4>
        <form onSubmit={handleSubmit}>
          <div className="row flex mb-6 gap-x-24 bg-gray-100 rounded-lg p-3">
         
            <div className="col">
              <div className="mb-3">
                <h1 className="text-sm">Nom du supermarcher</h1>
                <h1 className="text-sm font-bold">{viewshop?.store_name}</h1>
              </div>
              <div>
                <h1 className="text-sm">Téléphone</h1>
                <h1 className="text-sm font-bold">{viewshop?.phone}</h1>
              </div>
            </div>
            <div className="col">
              <div className="mb-3">
                <h1 className="text-sm">Responsable</h1>
                <h1 className="text-sm font-bold">{viewshop?.name}</h1>
              </div>
              <div>
                <h1 className="text-sm">Adresse</h1>
                <h1 className="text-sm font-bold">{viewshop?.adresse}</h1>
              </div>
            </div>
          </div>
          <div className="row flex gap-6 mb-5">
            <div className="col">
              <div className="">
                <h1 className="text-sm font-bold">Document</h1>
                <hr />
                <ImageWithFallback
                  className="border border-yellow-600 mt-3 rounded-lg w-full h-40 object-cover"
                  src={viewshop?.document_photo_path || ""}
                   debug={true}
                  alt="Document du supermarché"
                />
              </div>
            </div>
            <div className="col">
              <div className="">
                <h1 className="text-sm font-bold">Logo du supermarcher</h1>
                <hr />
                <ImageWithFallback
                  className="border border-yellow-600 mt-3 rounded-lg w-full h-40 object-cover"
                  src={viewshop?.profile_photo_path|| ""}
                   debug={true}
                  alt="Logo du supermarché"
                />
              </div>
            </div>
          </div>
          {viewshop?.status === "verifier" ? (
            <button
              className="mt-6 p-2 w-full border bg-red-600 rounded-xl mb-6 text-white"
              type="button"
              onClick={() => updateStatus("non-verifier")}
            >
              Bloquer le compte
            </button>
          ) : (
            <button
              className="mt-6 p-2 w-full border bg-yellow-600 rounded-xl mb-6 text-white"
              type="submit"
            >
              Valider le compte
            </button>
          )}
        </form>
      </Modal>
    </div>
  );
}
