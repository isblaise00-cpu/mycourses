import React, { useState } from "react";
import DeliveryTable from "../../components/deliver/DeliveryTable";
import axios from "axios";
import { DELIVER_URL, SEND_EMAIL_URL } from "../../constants/uri";
import { DeliveredType, deliveryLoader } from "../../constants/DelivereType";
import Modal from "../../components/shop/Modal";
import ImageWithFallback from "../../components/common/ImageWithFallback";
import { toast } from "sonner";
import { useLoaderData, useNavigate } from "react-router-dom";

export const Delivery = () => {
  const { deliveres } = useLoaderData() as deliveryLoader;
  const [loading, setLoading] = useState(false);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [viewsdelivere, setViewdelivere] = useState<DeliveredType | null>(null);
  const navigate = useNavigate();
  type SendEmailParams = {
    to: string;
    subject: string;
    message: string;
  };

  const handleEdit = (delivere: DeliveredType) => {
    setIsModalOpen(true);
    setViewdelivere(delivere);
    console.log(delivere);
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
        `${DELIVER_URL}/delivere/${viewsdelivere?.id}/status`,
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
          to: viewsdelivere?.email || "",
          subject: "MISE A JOUR DU STATUT DE VOTRE COMPTE",
          message: `Bonjour ${viewsdelivere?.name}, ${
            status === "verifier"
              ? "Félicitations ! Votre compte livreur a été validé avec succès. Vous pouvez désormais accéder a votre l'espace et éffectuer des livraisons. Nous sommes ravis de vous compter parmi nos partenaires. Si vous avez des questions ou besoin d'assistance, n'hésitez pas à nous contacter. Cordialement, L'équipe de MYCOURSES"
              : "Nous vous informons que votre compte livreur a été suspendu Veuillez nous contacter dès que possible pour clarifier cette situation ou régulariser votre compte. Nous restons disponibles pour toute assistance nécessaire. Cordialement, L'équipe de MYCOURSES"
          }`,
        });
        navigate(".", { replace: true });
        setIsModalOpen(false);
      }
    } catch (error: unknown) {
      console.error("Erreur:", error);
      const errorMessage = error && typeof error === 'object' && 'response' in error 
        ? (error.response as any)?.data?.message 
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
      <DeliveryTable deliveres={deliveres} onView={handleEdit} />
      <Modal isOpen={isModalOpen} onClose={() => setIsModalOpen(false)}>
        <h4 className="text-lg font-bold mb-6">Information du livreur</h4>
        <form onSubmit={handleSubmit}>
          <div className="row flex mb-6 gap-x-24 bg-gray-100 rounded-lg p-3">
            <div className="col">
              <div className="mb-3">
                <h1 className="text-sm">Nom</h1>
                <h1 className="text-sm font-bold">{viewsdelivere?.name}</h1>
              </div>
              <div className="mb-3">
                <h1 className="text-sm">Téléphone</h1>
                <h1 className="text-sm font-bold">{viewsdelivere?.phone}</h1>
              </div>
              <div className="mb-3">
                <h1 className="text-sm">Âge</h1>
                <h1 className="text-sm font-bold">{viewsdelivere?.age} ans</h1>
              </div>
              <div className="mb3">
                <h1 className="text-sm">Email</h1>
                <h1 className="text-sm font-bold">{viewsdelivere?.email}</h1>
              </div>
            </div>
            <div className="col">
              <div className="mb-3">
                <h1 className="text-sm">Adresse</h1>
                <h1 className="text-sm font-bold">{viewsdelivere?.adresse}</h1>
              </div>
              <div className="mb-3">
                <h1 className="text-sm">Type d'engin</h1>
                <h1 className="text-sm font-bold">{viewsdelivere?.type}</h1>
              </div>
              <div className="mb-3">
                <h1 className="text-sm">Model d'engin</h1>
                <h1 className="text-sm font-bold">{viewsdelivere?.modele}</h1>
              </div>
            </div>
          </div>
          <div className="row flex gap-6 mb-5">
            <div className="col">
              <div className="">
                <h1 className="text-sm font-bold">Carte d'identité</h1>
                <hr />
                <ImageWithFallback
                  className="border border-yellow-600 mt-3 rounded-lg w-full h-40 object-cover"
                  src={viewsdelivere?.cnib || ""}
                  alt="Carte d'identité"
                />
              </div>
            </div>
            <div className="col">
              <div className="">
                <h1 className="text-sm font-bold">Carte Grise</h1>
                <hr />
                <ImageWithFallback
                  className="border border-yellow-600 mt-3 rounded-lg w-full h-40 object-cover"
                  src={viewsdelivere?.carte_grise || ""}
                  alt="Carte Grise"
                />
              </div>
            </div>
          </div>
          <div className="row flex gap-6 mb-3">
            <div className="col">
              <div className="">
                <h1 className="text-sm font-bold">Engin</h1>
                <hr />
                <ImageWithFallback
                  className="border border-yellow-600 mt-3 rounded-lg w-full h-40 object-cover"
                  src={viewsdelivere?.engin || ""}
                  alt="Photo de l'engin"
                />
              </div>
            </div>
            <div className="col">
              <div className="">
                <h1 className="text-sm font-bold">Photo du livreur</h1>
                <hr />
                <ImageWithFallback
                  className="border border-yellow-600 mt-3 rounded-lg w-full h-40 object-cover"
                  src={viewsdelivere?.photo || ""}
                  alt="Photo du livreur"
                />
              </div>
            </div>
          </div>
          {viewsdelivere?.statut === "verifier" ? (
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
};
