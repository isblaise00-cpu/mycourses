import React, { useState } from "react";
import { AiOutlineClose } from "react-icons/ai";
import {
  FaUser,
  FaMotorcycle,
  FaBox,
  FaCalendarAlt,
  FaMapMarkerAlt,
  FaEnvelope,
  FaMoneyBillWave,
  FaPhoneAlt,
} from "react-icons/fa";
import { DeliveredType } from "../../constants/DelivereType";
import ImageWithFallback from "../common/ImageWithFallback";

interface LivreurDetailsModalProps {
  livreur: DeliveredType | null;
  onClose: () => void;
}

const LivreurDetailsModal: React.FC<LivreurDetailsModalProps> = ({
  livreur,
  onClose,
}) => {
  const [activeTab, setActiveTab] = useState<"infos" | "courses">("infos");

  if (!livreur) return null;

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-lg shadow-xl w-full max-w-4xl max-h-[90vh] overflow-y-auto">
        <div className="p-4 border-b flex justify-between items-center sticky top-0 bg-white z-10">
          <div className="flex items-center space-x-3">
            <img
              src={livreur.photo || "https://via.placeholder.com/100"}
              alt={livreur.name}
              className="w-12 h-12 rounded-full object-cover"
            />
            <div>
              <h2 className="font-bold text-lg">{livreur.name}</h2>
              <div className="flex items-center text-xs text-gray-500">
                <FaMotorcycle className="mr-1" />
                <span>
                  Livreur{" "}
                  {livreur.disponibilite === "actif" ? (
                    <span className="text-green-600 font-medium">• Actif</span>
                  ) : (
                    <span className="text-red-600 font-medium">• Inactif</span>
                  )}
                </span>
              </div>
            </div>
          </div>
          <button
            onClick={onClose}
            className="p-2 hover:bg-gray-100 rounded-full"
          >
            <AiOutlineClose size={20} />
          </button>
        </div>

        {/* Tabs */}
        <div className="border-b">
          <div className="flex">
            <button
              className={`px-4 py-2 font-medium text-sm ${
                activeTab === "infos"
                  ? "border-b-2 border-yellow-500 text-yellow-600"
                  : "text-gray-600"
              }`}
              onClick={() => setActiveTab("infos")}
            >
              Informations
            </button>
            <button
              className={`px-4 py-2 font-medium text-sm ${
                activeTab === "courses"
                  ? "border-b-2 border-yellow-500 text-yellow-600"
                  : "text-gray-600"
              }`}
              onClick={() => setActiveTab("courses")}
            >
              Courses ({livreur.total_courses || 0})
            </button>
          </div>
        </div>

        {/* Tab Content */}
        <div className="p-4">
          {activeTab === "infos" ? (
            <div className="space-y-4">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div className="bg-gray-50 p-4 rounded-lg">
                  <h3 className="font-semibold text-sm mb-3">Coordonnées</h3>
                  <div className="space-y-3">
                    <div className="flex items-start">
                      <FaPhoneAlt
                        size={16}
                        className="mr-2 mt-1 text-blue-500"
                      />
                      <div>
                        <p className="text-xs font-semibold">Téléphone</p>
                        <p className="text-sm">{livreur.phone}</p>
                      </div>
                    </div>
                    <div className="flex items-start">
                      <FaEnvelope
                        size={16}
                        className="mr-2 mt-1 text-blue-500"
                      />
                      <div>
                        <p className="text-xs font-semibold">Email</p>
                        <p className="text-sm">{livreur.email}</p>
                      </div>
                    </div>
                    <div className="flex items-start">
                      <FaMapMarkerAlt
                        size={16}
                        className="mr-2 mt-1 text-blue-500"
                      />
                      <div>
                        <p className="text-xs font-semibold">Adresse</p>
                        <p className="text-sm">{livreur.adresse}</p>
                      </div>
                    </div>
                  </div>
                </div>

                <div className="bg-yellow-50 p-4 rounded-lg">
                  <h3 className="font-semibold text-sm mb-3">Statistiques</h3>
                  <div className="space-y-3">
                    <div className="flex items-start">
                      <FaBox size={16} className="mr-2 mt-1 text-yellow-600" />
                      <div>
                        <p className="text-xs font-semibold">
                          Courses effectuées
                        </p>
                        <p className="text-2xl font-bold">
                          {livreur.total_courses || 0}
                        </p>
                      </div>
                    </div>
                    <div className="flex items-start">
                      <FaMoneyBillWave
                        size={16}
                        className="mr-2 mt-1 text-green-600"
                      />
                      <div>
                        <p className="text-xs font-semibold">Montant total</p>
                        <p className="text-2xl font-bold">
                          {livreur.montant_total || "0"} FCFA
                        </p>
                      </div>
                    </div>
                  </div>
                </div>
              </div>

              <div className="bg-gray-50 p-4 rounded-lg">
                <h3 className="font-semibold text-sm mb-3">Inscription</h3>
                <div className="flex items-start">
                  <FaCalendarAlt
                    size={16}
                    className="mr-2 mt-1 text-gray-500"
                  />
                  <div>
                    <p className="text-xs font-semibold">Date d'inscription</p>
                    <p className="text-sm">
                      {new Date(livreur.created_at).toLocaleDateString(
                        "fr-FR",
                        {
                          day: "2-digit",
                          month: "2-digit",
                          year: "numeric",
                          hour: "2-digit",
                          minute: "2-digit",
                        }
                      )}
                    </p>
                  </div>
                </div>
              </div>
            </div>
          ) : (
            <div>
              {!livreur.orders || livreur.orders.length === 0 ? (
                <div className="text-center p-8 text-gray-500">
                  Aucune course pour la période sélectionnée
                </div>
              ) : (
                <div className="space-y-4">
                  {livreur.orders.map((order) => (
                    <div
                      key={order.id}
                      className="border rounded-lg shadow-sm overflow-hidden"
                    >
                      <div className="bg-gray-50 p-3 flex justify-between items-center">
                        <div className="flex items-center space-x-3">
                          <ImageWithFallback
                            src={
                              order.shop_logo ||
                              "https://via.placeholder.com/40"
                            }
                            alt={order.shop_name}
                            className="w-8 h-8 rounded-full object-cover"
                            clickable={true}
                          />
                          <div>
                            <p className="font-medium text-sm">
                              {order.shop_name}
                            </p>
                            <p className="text-xs text-gray-500">
                              Réf: {order.ref}
                            </p>
                          </div>
                        </div>

                        <div className="text-right">
                          <p className="font-bold text-sm">2000 FCFA</p>
                          <p className="text-xs text-gray-500">
                            {new Date(order.created_at).toLocaleDateString(
                              "fr-FR",
                              {
                                day: "2-digit",
                                month: "2-digit",
                                year: "numeric",
                              }
                            )}
                          </p>
                        </div>
                      </div>

                      <div className="p-3">
                        <div className="grid grid-cols-1 md:grid-cols-2 gap-3 mb-3">
                          <div className="flex items-start">
                            <FaUser
                              size={16}
                              className="mr-2 mt-1 text-blue-500"
                            />
                            <div>
                              <p className="text-xs font-semibold">Client</p>
                              <p className="text-xs">{order.client_name}</p>
                              <p className="text-xs text-gray-500">
                                {order.client_phone}
                              </p>
                            </div>
                          </div>

                          <div className="flex items-start">
                            <FaMapMarkerAlt
                              size={16}
                              className="mr-2 mt-1 text-red-500"
                            />
                            <div>
                              <p className="text-xs font-semibold">Adresse</p>
                              <p className="text-xs">
                                {order.delivery_adresse}
                              </p>
                            </div>
                          </div>
                        </div>

                        <div className="mt-3">
                          <p className="text-xs font-semibold mb-2">
                            Produits ({order.products.length})
                          </p>
                          <div className="max-h-40 overflow-y-auto pr-1">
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
                                    <td className="p-2">
                                      {product.product_name}
                                    </td>
                                    <td className="p-2 text-right">
                                      {product.price} F
                                    </td>
                                    <td className="p-2 text-right">
                                      {product.nb}
                                    </td>
                                    <td className="p-2 text-right font-semibold">
                                      {product.total} F
                                    </td>
                                  </tr>
                                ))}
                              </tbody>
                            </table>
                          </div>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default LivreurDetailsModal;
