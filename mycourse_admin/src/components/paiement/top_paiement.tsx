import { useState } from "react";

interface TopPaiementProps {
  onSearch: (query: string) => void;
  onFilterChange: (filter: {
    type: number;
    startDate: string;
    endDate: string;
  }) => void;
  isLoading?: boolean; // Nouvelle prop pour indiquer l'état de chargement
}

const TPaiement: React.FC<TopPaiementProps> = ({
  onSearch,
  onFilterChange,
  isLoading = false,
}) => {
  // Initialiser avec la valeur par défaut (2 = Supermarchés)
  const [filterType] = useState<number>(2);
  const [startDate, setStartDate] = useState<string>("");
  const [endDate, setEndDate] = useState<string>("");
  const [dateError, setDateError] = useState<string>("");

  const handleSearchChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    onSearch(e.target.value);
  };

  // Fonction supprimée car non utilisée

  const handleStartDateChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const newStartDate = e.target.value;
    setStartDate(newStartDate);

    // Vérifier si la date de fin est antérieure à la nouvelle date de début
    if (endDate && newStartDate && new Date(endDate) < new Date(newStartDate)) {
      setDateError(
        "La date de fin ne peut pas être antérieure à la date de début"
      );
    } else {
      setDateError("");
      // Si les deux dates sont renseignées, déclencher le filtre
      if (newStartDate && endDate) {
        onFilterChange({ type: filterType, startDate: newStartDate, endDate });
      }
    }
  };

  const handleEndDateChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const newEndDate = e.target.value;
    setEndDate(newEndDate);

    // Vérifier si la nouvelle date de fin est antérieure à la date de début
    if (startDate && newEndDate && new Date(newEndDate) < new Date(startDate)) {
      setDateError(
        "La date de fin ne peut pas être antérieure à la date de début"
      );
    } else {
      setDateError("");
      // Si les deux dates sont renseignées, déclencher le filtre
      if (startDate && newEndDate) {
        onFilterChange({ type: filterType, startDate, endDate: newEndDate });
      }
    }
  };

  return (
    <div className="flex flex-col md:flex-row justify-between gap-4">
      <h1 className="text-2xl font-bold">Paiement - Supermarché</h1>
      <div className="flex flex-col md:flex-row gap-2">
        <div className="flex flex-col md:flex-row gap-3">
          <div className="relative">
            <label
              htmlFor="searchInput"
              className="block text-xs font-medium text-gray-700 mb-1"
            >
              Recherche
            </label>
            <input
              id="searchInput"
              type="text"
              placeholder="par le nom ..."
              className="bg-white px-4 py-2 text-xs rounded-lg focus:outline-0 focus:ring-2 focus:ring-yellow-600"
              onChange={handleSearchChange}
              disabled={isLoading}
            />
          </div>

          <div className="flex flex-col md:flex-row gap-2">
            <div className="relative">
              <label
                htmlFor="startDate"
                className="block text-xs font-medium text-gray-700 mb-1"
              >
                Du
              </label>
              <input
                id="startDate"
                type="date"
                className="bg-white px-4 py-2 text-xs rounded-lg focus:outline-0 focus:ring-2 focus:ring-yellow-600"
                value={startDate}
                onChange={handleStartDateChange}
                disabled={isLoading}
              />
            </div>

            <div className="relative">
              <label
                htmlFor="endDate"
                className="block text-xs font-medium text-gray-700 mb-1"
              >
                Au
              </label>
              <input
                id="endDate"
                type="date"
                className="bg-white px-4 py-2 text-xs rounded-lg focus:outline-0 focus:ring-2 focus:ring-yellow-600"
                value={endDate}
                min={startDate} // Empêche la sélection de dates antérieures à la date de début
                onChange={handleEndDateChange}
                disabled={isLoading}
              />
            </div>
          </div>

          {dateError && (
            <div className="text-red-500 text-xs mt-1">{dateError}</div>
          )}

          {isLoading && (
            <div className="text-yellow-600 text-xs mt-1">
              Chargement en cours...
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default TPaiement;
