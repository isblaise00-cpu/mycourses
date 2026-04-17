import { useState } from "react";
import { useLoaderData } from "react-router-dom";
import { DeliveredType, deliveryLoader } from "../../constants/DelivereType";
import PaiementDelTable from "../../components/paiement/paiement-del_table";
import TDelPaiement from "../../components/paiement/top_del_paiment";
import axios from "axios";
import { DELIVER_URL } from "../../constants/uri";
import LivreurDetailsModal from "../../components/deliver/modal_delivere_detail";

interface FilterState {
  type: number;
  startDate: string;
  endDate: string;
}

const PaiementLivreur = () => {
  const { deliveres: initialShops, message: initialMessage } =
    useLoaderData() as deliveryLoader;
  const [deliveres, setDelivere] = useState<DeliveredType[]>(initialShops);
  const [message, setMessage] = useState<string | null>(initialMessage);
  const [loading, setLoading] = useState(false);
  const [searchQuery, setSearchQuery] = useState("");
  const [selectedItem, setSelectedItem] = useState<DeliveredType | null>(null);
  const handleSearch = (query: string) => {
    setSearchQuery(query);
  };

  const handleFilterChange = async (newFilters: FilterState) => {
    // Si les deux dates sont renseignées, déclencher l'appel API
    if (newFilters.startDate && newFilters.endDate) {
      setLoading(true);
      try {
        const response = await axios.get(`${DELIVER_URL}/deliveres`, {
          params: {
            startDate: newFilters.startDate,
            endDate: newFilters.endDate,
          },
        });

        if (response.data.success) {
          console.log(response.data);
          setDelivere(response.data.deliveres);
          setMessage(null);
        } else {
          setDelivere([]);
          setMessage("Aucune donnée trouvée pour cette période");
        }
      } catch (error) {
        console.error("Erreur lors du filtrage par date:", error);
        setMessage("Erreur lors de la récupération des données");
      } finally {
        setLoading(false);
      }
    }
  };

  const handleViewItem = (item: DeliveredType) => {
    setSelectedItem(item);
    console.log("Viewing item details:", item);
  };

  const handleCloseModal = () => {
    setSelectedItem(null);
  };

  const filterDelivere = deliveres.filter((deliveres) =>
    searchQuery
      ? deliveres.name?.toLowerCase().includes(searchQuery.toLowerCase())
      : true
  );

  return (
    <div className="p-6">
      <TDelPaiement
        onSearch={handleSearch}
        onFilterChange={handleFilterChange}
        isLoading={loading}
      />
      {message ? (
        <div className="flex items-center justify-center pt-10">
          <p className="text-sm text-red-500 p-5">{message}</p>
        </div>
      ) : (
        <>
          {filterDelivere.length === 0 ? (
            <div className="flex items-center justify-center pt-10">
              <p className="text-sm text-red-500 p-5">Aucun livreur trouvé.</p>
            </div>
          ) : (
            <PaiementDelTable
              delivere={filterDelivere}
              onView={handleViewItem}
            />
          )}
          {selectedItem && (
            <LivreurDetailsModal
              livreur={selectedItem}
              onClose={handleCloseModal}
            />
          )}
        </>
      )}
    </div>
  );
};

export default PaiementLivreur;
