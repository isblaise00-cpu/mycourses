import React, { useState } from "react";
import {
  AiOutlineClose,
  AiOutlineFilePdf,
  AiOutlineDownload,
} from "react-icons/ai";
import {
  FaUser,
  FaMotorcycle,
  FaCalendarAlt,
  FaMapMarkerAlt,
} from "react-icons/fa";
import { ShopType } from "../../constants/shopType";
import axios from "axios";
import { PAY_SHOP_URL, SEND_EMAIL_URL } from "../../constants/uri";
import { toast } from "sonner";
import PaymentConfirmationModal from "./confirm_paiement";
import ImageWithFallback from "../common/ImageWithFallback";
import {
  PDFDownloadLink,
  Document,
  Page,
  Text,
  View,
  StyleSheet,
  pdf,
} from "@react-pdf/renderer";

interface ShopDetailsModalProps {
  shop: ShopType | null;
  onClose: () => void;
  startDate: string;
  endDate: string;
}

type SendEmailParams = {
  to: string;
  subject: string;
  message: string;
  pdfBlob: Blob;
  proofFile?: File;
};

interface PdfDocumentProps {
  shop: ShopType;
  startDate: string;
  endDate: string;
}

// Définition des styles pour le PDF
const styles = StyleSheet.create({
  page: {
    padding: 30,
    fontFamily: "Helvetica",
  },
  header: {
    marginBottom: 20,
    textAlign: "center",
  },
  title: {
    fontSize: 16,
    marginBottom: 10,
    fontWeight: "bold",
  },
  subtitle: {
    fontSize: 12,
    marginBottom: 5,
  },
  infoSection: {
    marginBottom: 15,
  },
  sectionTitle: {
    fontSize: 12,
    fontWeight: "bold",
    marginBottom: 5,
  },
  infoRow: {
    flexDirection: "row",
    marginBottom: 3,
  },
  infoLabel: {
    fontSize: 10,
    width: 80,
  },
  infoValue: {
    fontSize: 10,
  },
  orderSection: {
    marginBottom: 20,
    borderBottom: "1px solid #ccc",
    paddingBottom: 10,
  },
  orderHeader: {
    fontSize: 11,
    fontWeight: "bold",
    marginBottom: 5,
    backgroundColor: "#f3f4f6",
    padding: 5,
  },
  orderInfo: {
    fontSize: 9,
    marginBottom: 3,
    marginLeft: 10,
  },
  productsTable: {
    marginTop: 10,
    fontSize: 9,
    width: "100%",
  },
  tableHeader: {
    flexDirection: "row",
    borderBottomWidth: 1,
    borderBottomColor: "#ccc",
    backgroundColor: "#f3f4f6",
    paddingVertical: 3,
  },
  tableRow: {
    flexDirection: "row",
    borderBottomWidth: 1,
    borderBottomColor: "#eee",
    paddingVertical: 3,
  },
  tableFooter: {
    flexDirection: "row",
    paddingVertical: 3,
    borderTopWidth: 1,
    borderTopColor: "#ccc",
    fontWeight: "bold",
  },
  productCol: {
    flex: 2,
    paddingHorizontal: 3,
  },
  priceCol: {
    flex: 1,
    textAlign: "right",
    paddingHorizontal: 3,
  },
  qtyCol: {
    flex: 0.5,
    textAlign: "right",
    paddingHorizontal: 3,
  },
  totalCol: {
    flex: 1,
    textAlign: "right",
    paddingHorizontal: 3,
  },
  footer: {
    position: "absolute",
    bottom: 30,
    left: 30,
    right: 30,
    textAlign: "center",
    fontSize: 8,
    color: "#666",
  },
  emptyOrders: {
    fontSize: 12,
    textAlign: "center",
    marginTop: 20,
    color: "#666",
  },
  summaryBox: {
    backgroundColor: "#FFFBEA",
    padding: 10,
    marginBottom: 15,
    borderRadius: 5,
  },
  summaryTotal: {
    fontSize: 14,
    fontWeight: "bold",
    color: "#B45309",
    marginBottom: 5,
  },
  summaryPeriod: {
    fontSize: 9,
    color: "#666",
  },
});

// Composant PDF Document
const ShopPdfDocument: React.FC<PdfDocumentProps> = ({
  shop,
  startDate,
  endDate,
}) => (
  <Document>
    <Page size="A4" style={styles.page}>
      <View style={styles.header}>
        <Text style={styles.title}>Détails du paiement</Text>
      </View>

      <View style={styles.summaryBox}>
        <Text style={styles.sectionTitle}>
          Résumé des ventes - {shop.store_name}
        </Text>
        <Text style={styles.summaryTotal}>
          {shop.total_filtered_sales} FCFA
        </Text>
        <Text style={styles.summaryPeriod}>
          Période: {new Date(startDate).toLocaleDateString("fr-FR")} au{" "}
          {new Date(endDate).toLocaleDateString("fr-FR")}
        </Text>
      </View>

      {!shop.orders || shop.orders.length === 0 ? (
        <View>
          <Text style={styles.emptyOrders}>
            Aucune commande pour la période sélectionnée
          </Text>
        </View>
      ) : (
        <View>
          <Text style={styles.sectionTitle}>
            Liste des commandes ({shop.orders.length})
          </Text>

          {shop.orders.map((order) => (
            <View key={order.id} style={styles.orderSection}>
              <View style={styles.orderHeader}>
                <Text>Réf: {order.ref}</Text>
              </View>

              <View style={styles.infoRow}>
                <Text style={styles.infoLabel}>Date:</Text>
                <Text style={styles.infoValue}>
                  {new Date(order.created_at).toLocaleDateString("fr-FR", {
                    day: "2-digit",
                    month: "2-digit",
                    year: "numeric",
                    hour: "2-digit",
                    minute: "2-digit",
                  })}
                </Text>
              </View>

              <View style={styles.infoRow}>
                <Text style={styles.infoLabel}>Client:</Text>
                <Text style={styles.infoValue}>{order.client_name}</Text>
              </View>

              <View style={styles.infoRow}>
                <Text style={styles.infoLabel}>Adresse:</Text>
                <Text style={styles.infoValue}>{order.delivery_adresse}</Text>
              </View>

              {order.livraison === "Oui" && (
                <View style={styles.infoRow}>
                  <Text style={styles.infoLabel}>Livreur:</Text>
                  <Text style={styles.infoValue}>
                    {order.livreur_name || "Non assigné"}
                  </Text>
                </View>
              )}

              <View style={styles.infoRow}>
                <Text style={styles.infoLabel}>Statut:</Text>
                <Text style={styles.infoValue}>{order.status}</Text>
              </View>

              <View style={styles.productsTable}>
                <Text style={styles.sectionTitle}>Produits</Text>

                <View style={styles.tableHeader}>
                  <Text style={styles.productCol}>Produit</Text>
                  <Text style={styles.priceCol}>Prix</Text>
                  <Text style={styles.qtyCol}>Qté</Text>
                  <Text style={styles.totalCol}>Total</Text>
                </View>

                {order.products.map((product) => (
                  <View key={product.id} style={styles.tableRow}>
                    <Text style={styles.productCol}>
                      {product.product_name}
                    </Text>
                    <Text style={styles.priceCol}>{product.price} F</Text>
                    <Text style={styles.qtyCol}>{product.nb}</Text>
                    <Text style={styles.totalCol}>{product.total} F</Text>
                  </View>
                ))}

                <View style={styles.tableFooter}>
                  <Text style={styles.productCol}></Text>
                  <Text style={styles.priceCol}></Text>
                  <Text style={styles.qtyCol}>Total</Text>
                  <Text style={styles.totalCol}>{order.total_amount} F</Text>
                </View>
              </View>
            </View>
          ))}
        </View>
      )}

      <View style={styles.footer}>
        <Text>Généré le {new Date().toLocaleDateString("fr-FR")}</Text>
      </View>
    </Page>
  </Document>
);

const ShopDetailsModal: React.FC<ShopDetailsModalProps> = ({
  shop,
  onClose,
  startDate,
  endDate,
}) => {
  const [showPaymentModal, setShowPaymentModal] = useState(false);

  if (!shop) return null;

  const handlePaymentClick = () => {
    setShowPaymentModal(true);
  };

  const sendEmailWithAttachments = async ({
    to,
    subject,
    message,
    pdfBlob,
    proofFile,
  }: SendEmailParams) => {
    const formData = new FormData();
    formData.append("to", to);
    formData.append("subject", subject);
    formData.append("message", message);
    formData.append(
      "files",
      new File([pdfBlob], "paiement.pdf", { type: "application/pdf" })
    );

    if (proofFile instanceof File) {
      formData.append("files", proofFile); // deuxième pièce jointe
    }

    try {
      const response = await axios.post(
        `${SEND_EMAIL_URL}/send/email-with-attachments`,
        formData,
        {
          headers: {
            "Content-Type": "multipart/form-data",
          },
        }
      );

      if (response.data.success) {
        console.log("Email envoyé avec pièces jointes !");
      }
    } catch (err) {
      console.error("Erreur envoi email:", err);
    }
  };

  const handlePaymentConfirm = async (paymentData: any) => {
    try {
      const formData = new FormData();

      formData.append("shop_id", paymentData.shop_id);
      formData.append("montant", paymentData.montant);
      formData.append("date_debut", paymentData.date_debut);
      formData.append("date_fin", paymentData.date_fin);
      formData.append("methode_paiement", paymentData.methode_paiement);
      formData.append("commentaire", paymentData.commentaire || "");

      // Vérifier si preuve_paiement est un fichier ou non
      if (paymentData.preuve_paiement instanceof File) {
        formData.append("preuve_paiement", paymentData.preuve_paiement);
      }
      const pdfBlob = await pdf(
        <ShopPdfDocument shop={shop} startDate={startDate} endDate={endDate} />
      ).toBlob();

      // Ajouter le PDF généré au formData
      formData.append(
        "pdf_facture",
        new File([pdfBlob], "facture.pdf", { type: "application/pdf" })
      );

      const response = await axios.post(
        `${PAY_SHOP_URL}/paiement/shop`,
        formData,
        {
          headers: {
            "Content-Type": "multipart/form-data", // Important pour FormData
          },
        }
      );

      const data = response.data;

      if (data.success) {
        toast.success("Paiement effectué avec succès !");
        const blob = await pdf(
          <ShopPdfDocument
            shop={shop}
            startDate={startDate}
            endDate={endDate}
          />
        ).toBlob();

        await sendEmailWithAttachments({
          to: shop.email,
          subject: "Paiement",
          message: `Bonjour ${shop.store_name},votre paiement du ${startDate} au ${endDate} à été éffectuer. Veuillez trouver ci-joint votre relevé de paiement et la preuve de virement.`,
          pdfBlob: blob,
          proofFile: paymentData.preuve_paiement, // fichier image ou PDF, uploadé par l'utilisateur
        });
        setShowPaymentModal(false);
        onClose();
      } else {
        toast.error(`Erreur: ${data.message}`);
      }
    } catch (error) {
      console.error("Erreur lors du paiement:", error);
      if (axios.isAxiosError(error) && error.response) {
        toast.error(
          `Erreur: ${error.response.data.message || "Une erreur est survenue"}`
        );
      } else {
        toast.error("Une erreur est survenue lors du paiement");
      }
    }
  };

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-lg shadow-xl w-full max-w-4xl max-h-[90vh] overflow-y-auto">
        <div className="p-4 border-b flex justify-between items-center sticky top-0 bg-white z-10">
          <div className="flex items-center space-x-3">
            <ImageWithFallback
              src={shop.profile_photo_path}
              showClickToZoom ={false}
              alt={shop.store_name}
              className="w-10 h-10 rounded-full object-cover"
              clickable={true}
            />
            <div>
              <h2 className="font-bold text-lg">{shop.store_name}</h2>
              <p className="text-xs text-gray-500">
                {shop.email} | {shop.phone}
              </p>
            </div>
          </div>
          <div className="flex items-center space-x-2">
            <PDFDownloadLink
              document={
                <ShopPdfDocument
                  shop={shop}
                  startDate={startDate}
                  endDate={endDate}
                />
              }
              fileName={`paiement_${shop.store_name}_${
                new Date().toISOString().split("T")[0]
              }.pdf`}
              className="p-2 hover:bg-gray-100 rounded-full flex items-center space-x-1 text-blue-600"
              title="Générer un PDF"
            >
              {({ loading }) =>
                loading ? (
                  <span className="flex items-center space-x-1">
                    <svg
                      className="animate-spin h-4 w-4 text-blue-600"
                      xmlns="http://www.w3.org/2000/svg"
                      fill="none"
                      viewBox="0 0 24 24"
                    >
                      <circle
                        className="opacity-25"
                        cx="12"
                        cy="12"
                        r="10"
                        stroke="currentColor"
                        strokeWidth="4"
                      ></circle>
                      <path
                        className="opacity-75"
                        fill="currentColor"
                        d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
                      ></path>
                    </svg>
                    <span className="text-xs">Génération...</span>
                  </span>
                ) : (
                  <>
                    <AiOutlineFilePdf size={20} />
                    <span className="text-xs hidden md:inline">PDF</span>
                  </>
                )
              }
            </PDFDownloadLink>
            <button
              onClick={onClose}
              className="p-2 hover:bg-gray-100 rounded-full"
            >
              <AiOutlineClose size={20} />
            </button>
          </div>
        </div>

        <div className="p-4">
          <div className="bg-yellow-50 p-3 rounded-lg mb-4">
            <h3 className="font-bold text-sm mb-1">Résumé des ventes</h3>
            <p className="text-lg font-bold text-yellow-600">
              {shop.total_filtered_sales} FCFA
            </p>
            <p className="text-xs text-gray-500 mt-1">
              Période: {new Date(startDate).toLocaleDateString("fr-FR")} au{" "}
              {new Date(endDate).toLocaleDateString("fr-FR")}
            </p>
          </div>

          {!shop.orders || shop.orders.length === 0 ? (
            <div className="text-center p-8 text-gray-500">
              Aucune commande pour la période sélectionnée
            </div>
          ) : (
            <div className="space-y-4">
              <h3 className="font-bold text-sm">
                Liste des commandes ({shop.orders.length})
              </h3>

              {shop.orders.map((order) => (
                <div key={order.id} className="border rounded-lg shadow-sm">
                  <div className="bg-gray-50 p-3 rounded-t-lg flex justify-between">
                    <div>
                      <span className="font-bold text-xs">
                        Réf: {order.ref}
                      </span>
                      <div className="flex items-center text-xs text-gray-500 mt-1">
                        <FaCalendarAlt size={12} className="mr-1" />
                        {new Date(order.created_at).toLocaleDateString(
                          "fr-FR",
                          {
                            day: "2-digit",
                            month: "2-digit",
                            year: "numeric",
                            hour: "2-digit",
                            minute: "2-digit",
                          }
                        )}
                      </div>
                    </div>
                    <div className="text-right">
                      <span className="inline-block px-2 py-1 text-xs rounded-full bg-green-100 text-green-800">
                        {order.status}
                      </span>
                    </div>
                  </div>

                  <div className="p-3">
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-3 mb-3">
                      <div className="flex items-start">
                        <FaUser size={16} className="mr-2 mt-1 text-blue-500" />
                        <div>
                          <p className="text-xs font-semibold">Client</p>
                          <p className="text-xs">{order.client_name}</p>
                        </div>
                      </div>

                      {order.livraison === "Oui" && (
                        <div className="flex items-start">
                          <FaMotorcycle
                            size={16}
                            className="mr-2 mt-1 text-green-500"
                          />
                          <div>
                            <p className="text-xs font-semibold">Livreur</p>
                            <p className="text-xs">
                              {order.livreur_name || "Non assigné"}
                            </p>
                          </div>
                        </div>
                      )}

                      <div className="flex items-start">
                        <FaMapMarkerAlt
                          size={16}
                          className="mr-2 mt-1 text-red-500"
                        />
                        <div>
                          <p className="text-xs font-semibold">Adresse</p>
                          <p className="text-xs">{order.delivery_adresse}</p>
                        </div>
                      </div>
                    </div>

                    <div className="mt-4">
                      <p className="text-xs font-semibold mb-2">Produits</p>
                      <table className="w-full text-xs">
                        <thead className="bg-gray-50">
                          <tr>
                            <th className="p-2 text-left">Produit</th>
                            <th className="p-2 text-right">Prix</th>
                            <th className="p-2 text-right">Qté</th>
                            <th className="p-2 text-right">Total</th>
                          </tr>
                        </thead>
                        <tbody>
                          {order.products.map((product) => (
                            <tr key={product.id} className="border-t">
                              <td className="p-2">{product.product_name}</td>
                              <td className="p-2 text-right">
                                {product.price} F
                              </td>
                              <td className="p-2 text-right">{product.nb}</td>
                              <td className="p-2 text-right font-semibold">
                                {product.total} F
                              </td>
                            </tr>
                          ))}
                        </tbody>
                        <tfoot className="border-t">
                          <tr>
                            <td
                              colSpan={3}
                              className="p-2 text-right font-bold"
                            >
                              Total
                            </td>
                            <td className="p-2 text-right font-bold">
                              {order.total_amount} F
                            </td>
                          </tr>
                        </tfoot>
                      </table>
                    </div>
                  </div>
                </div>
              ))}
              <div className="flex gap-3">
                <button
                  onClick={handlePaymentClick}
                  className="flex-1 border border-green-500 text-sm bg-green-500 rounded-lg py-3 text-center text-white hover:bg-green-600 transition"
                >
                  Effectuer le paiement
                </button>
                <PDFDownloadLink
                  document={
                    <ShopPdfDocument
                      shop={shop}
                      startDate={startDate}
                      endDate={endDate}
                    />
                  }
                  fileName={`paiement_${shop.store_name}_${
                    new Date().toISOString().split("T")[0]
                  }.pdf`}
                  className="flex items-center justify-center gap-2 border border-blue-500 text-sm bg-blue-500 rounded-lg py-3 px-4 text-center text-white hover:bg-blue-600 transition"
                >
                  {({ loading }) =>
                    loading ? (
                      "Génération..."
                    ) : (
                      <>
                        <AiOutlineDownload size={16} />
                        Télécharger le PDF
                      </>
                    )
                  }
                </PDFDownloadLink>
              </div>
            </div>
          )}
        </div>
      </div>

      {showPaymentModal && (
        <PaymentConfirmationModal
          shop={shop}
          startDate={startDate}
          endDate={endDate}
          totalAmount={shop.total_filtered_sales}
          onClose={() => setShowPaymentModal(false)}
          onConfirm={handlePaymentConfirm}
        />
      )}
    </div>
  );
};

export default ShopDetailsModal;
