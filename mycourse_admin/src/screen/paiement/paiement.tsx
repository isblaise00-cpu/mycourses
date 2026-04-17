import { useState } from "react";
import TPaiement from "../../components/paiement/top_paiement";
import { useLoaderData } from "react-router-dom";
import { ShopLoader, ShopType } from "../../constants/shopType";
import PaiementTable from "../../components/paiement/paiement_table";
import axios from "axios";
import { AUTH_URL } from "../../constants/uri";
import ShopDetailsModal from "../../components/paiement/shop_detail";
// Assurez-vous que cette importation est correcte

interface FilterState {
  type: number;
  startDate: string;
  endDate: string;
}

const Paiement = () => {
  // Données initiales chargées par le loader
  const { shops: initialShops, message: initialMessage } =
    useLoaderData() as ShopLoader;

  const [shops, setShops] = useState<ShopType[]>(initialShops);
  const [message, setMessage] = useState<string | null>(initialMessage);
  const [searchQuery, setSearchQuery] = useState("");
  const [filters, setFilters] = useState<FilterState>({
    type: 2,
    startDate: "",
    endDate: "",
  });
  const [loading, setLoading] = useState(false);
  const [selectedItem, setSelectedItem] = useState<ShopType | null>(null);

  // Handle search input changes
  const handleSearch = (query: string) => {
    setSearchQuery(query);
  };

  // Handle filter changes with API call when both dates are provided
  const handleFilterChange = async (newFilters: FilterState) => {
    setFilters(newFilters);

    // Si les deux dates sont renseignées, déclencher l'appel API
    if (newFilters.startDate && newFilters.endDate) {
      setLoading(true);
      try {
        const response = await axios.get(`${AUTH_URL}/shop-list`, {
          params: {
            startDate: newFilters.startDate,
            endDate: newFilters.endDate,
          },
        });

        if (response.data.success) {
          console.log(response.data);
          setShops(response.data.shops);
          setMessage(null);
        } else {
          setShops([]);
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

  // Handle view item details
  const handleViewItem = (item: ShopType) => {
    setSelectedItem(item);
    console.log("Viewing item details:", item);
  };

  const handleCloseModal = () => {
    setSelectedItem(null);
  };

  // Filtrer les shops par la recherche textuelle (côté client)
  const filteredShops = shops.filter((shop) =>
    searchQuery
      ? shop.store_name?.toLowerCase().includes(searchQuery.toLowerCase())
      : true
  );

  return (
    <div className="p-6">
      <TPaiement
        onSearch={handleSearch}
        onFilterChange={handleFilterChange}
        isLoading={loading}
      />

      {loading ? (
        <div className="flex items-center justify-center pt-10">
          <p className="text-sm p-5">Chargement des données...</p>
        </div>
      ) : message ? (
        <div className="flex items-center justify-center pt-10">
          <p className="text-sm text-red-500 p-5">{message}</p>
        </div>
      ) : (
        <>
          {filteredShops.length === 0 ? (
            <div className="flex items-center justify-center pt-10">
              <p className="text-sm text-red-500 p-5">
                Aucun supermarché trouvé.
              </p>
            </div>
          ) : (
            <PaiementTable shop={filteredShops} onView={handleViewItem} />
          )}
        </>
      )}

      {selectedItem && (
        <ShopDetailsModal
          startDate={filters.startDate} // utilisez filters au lieu de newFilters qui n'existe pas dans ce scope
          endDate={filters.endDate}
          shop={selectedItem}
          onClose={handleCloseModal}
        />
      )}
    </div>
  );
};

export default Paiement;
