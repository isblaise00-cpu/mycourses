import { useState } from "react";
import {
  MdEdit,
  MdDelete,
  MdAdd,
  MdFileDownload,
  MdFileUpload,
} from "react-icons/md";
import { CategorieType } from "../../constants/categorieType";

interface CategorieTableProps {
  categories: CategorieType[];
  onView: (categorie: CategorieType) => void;
  onAdd: () => void;
  onDelete: (categorie: CategorieType) => void;
  onImport: () => void;
  onExportTemplate: () => void;
}

export const CategorieTable = ({
  categories,
  onView,
  onAdd,
  onDelete,
  onImport,
  onExportTemplate,
}: CategorieTableProps) => {
  const [currentPage, setCurrentPage] = useState(1);
  const [searchTerm, setSearchTerm] = useState("");
  const [selectedSecteur, setSelectedSecteur] = useState("");
  const [selectedRayon, setSelectedRayon] = useState("");
  const itemsPerPage = 10;

  // Filtrer les catégories
  const filteredCategories = categories.filter((categorie) => {
    const matchesSearch =
      categorie.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      categorie.rayon_name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      categorie.secteur_name?.toLowerCase().includes(searchTerm.toLowerCase());

    const matchesSecteur =
      selectedSecteur === "" || categorie.secteur_name === selectedSecteur;

    const matchesRayon =
      selectedRayon === "" || categorie.rayon_name === selectedRayon;

    return matchesSearch && matchesSecteur && matchesRayon;
  });

  const indexOfLastItem = currentPage * itemsPerPage;
  const indexOfFirstItem = indexOfLastItem - itemsPerPage;
  const currentCategories = filteredCategories.slice(
    indexOfFirstItem,
    indexOfLastItem
  );
  const totalPages = Math.ceil(filteredCategories.length / itemsPerPage);

  // Extraire les secteurs et rayons uniques pour les filtres
  const uniqueSecteurs = [
    ...new Set(categories.map((c) => c.secteur_name).filter(Boolean)),
  ];
  const uniqueRayons = [
    ...new Set(
      categories
        .filter(
          (c) => selectedSecteur === "" || c.secteur_name === selectedSecteur
        )
        .map((c) => c.rayon_name)
        .filter(Boolean)
    ),
  ];

  const formatDate = (dateString: string | undefined) => {
    if (!dateString) return "N/A";
    return new Date(dateString).toLocaleDateString("fr-FR");
  };

  const paginate = (pageNumber: number) => setCurrentPage(pageNumber);

  const resetFilters = () => {
    setSearchTerm("");
    setSelectedSecteur("");
    setSelectedRayon("");
    setCurrentPage(1);
  };

  return (
    <div className="bg-white p-4 rounded-lg shadow">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center mb-4 gap-4">
        <h2 className="text-xl font-semibold text-gray-800">
          Gestion des Catégories
        </h2>

        <div className="flex flex-col sm:flex-row gap-2">
          <button
            onClick={onExportTemplate}
            className="bg-green-600 hover:bg-green-700 text-white px-3 py-2 rounded-lg flex items-center gap-2 transition-colors text-sm"
          >
            <MdFileDownload size={18} />
            Template Excel
          </button>
          <button
            onClick={onImport}
            className="bg-blue-600 hover:bg-blue-700 text-white px-3 py-2 rounded-lg flex items-center gap-2 transition-colors text-sm"
          >
            <MdFileUpload size={18} />
            Importer
          </button>
          <button
            onClick={onAdd}
            className="bg-yellow-600 hover:bg-yellow-700 text-white px-3 py-2 rounded-lg flex items-center gap-2 transition-colors text-sm"
          >
            <MdAdd size={18} />
            Ajouter une catégorie
          </button>
        </div>
      </div>

      {/* Filtres */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-4">
        <div>
          <input
            type="text"
            placeholder="Rechercher..."
            value={searchTerm}
            onChange={(e) => {
              setSearchTerm(e.target.value);
              setCurrentPage(1);
            }}
            className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-yellow-500 focus:border-transparent"
          />
        </div>

        <div>
          <select
            value={selectedSecteur}
            onChange={(e) => {
              setSelectedSecteur(e.target.value);
              setSelectedRayon(""); // Reset rayon quand secteur change
              setCurrentPage(1);
            }}
            className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-yellow-500 focus:border-transparent"
          >
            <option value="">Tous les secteurs</option>
            {uniqueSecteurs.map((secteur) => (
              <option key={secteur} value={secteur}>
                {secteur}
              </option>
            ))}
          </select>
        </div>

        <div>
          <select
            value={selectedRayon}
            onChange={(e) => {
              setSelectedRayon(e.target.value);
              setCurrentPage(1);
            }}
            className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-yellow-500 focus:border-transparent"
            disabled={selectedSecteur === ""}
          >
            <option value="">Tous les rayons</option>
            {uniqueRayons.map((rayon) => (
              <option key={rayon} value={rayon}>
                {rayon}
              </option>
            ))}
          </select>
        </div>

        <div>
          <button
            onClick={resetFilters}
            className="w-full px-3 py-2 bg-gray-200 text-gray-700 rounded-md hover:bg-gray-300 transition-colors"
          >
            Réinitialiser
          </button>
        </div>
      </div>

      <div className="overflow-x-auto">
        <table className="w-full table-auto">
          <thead>
            <tr className="bg-gray-50">
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Nom de la catégorie
              </th>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Rayon
              </th>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Secteur
              </th>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Date de création
              </th>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Actions
              </th>
            </tr>
          </thead>
          <tbody className="bg-white divide-y divide-gray-200">
            {currentCategories.length > 0 ? (
              currentCategories.map((categorie) => (
                <tr key={categorie.id} className="hover:bg-gray-50">
                  <td className="px-4 py-4 whitespace-nowrap">
                    <div className="text-sm font-medium text-gray-900">
                      {categorie.name}
                    </div>
                  </td>
                  <td className="px-4 py-4 whitespace-nowrap">
                    <div className="text-sm text-gray-600">
                      <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                        {categorie.rayon_name || "N/A"}
                      </span>
                    </div>
                  </td>
                  <td className="px-4 py-4 whitespace-nowrap">
                    <div className="text-sm text-gray-600">
                      <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                        {categorie.secteur_name || "N/A"}
                      </span>
                    </div>
                  </td>
                  <td className="px-4 py-4 whitespace-nowrap">
                    <div className="text-sm text-gray-500">
                      {formatDate(categorie.created_at)}
                    </div>
                  </td>
                  <td className="px-4 py-4 whitespace-nowrap text-sm font-medium">
                    <div className="flex space-x-2">
                      <button
                        onClick={() => onView(categorie)}
                        className="text-yellow-600 hover:text-yellow-900 p-2 rounded-full hover:bg-yellow-100 transition-colors"
                        title="Modifier"
                      >
                        <MdEdit size={18} />
                      </button>
                      <button
                        onClick={() => onDelete(categorie)}
                        className="text-red-600 hover:text-red-900 p-2 rounded-full hover:bg-red-100 transition-colors"
                        title="Supprimer"
                      >
                        <MdDelete size={18} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))
            ) : (
              <tr>
                <td colSpan={5} className="px-4 py-8 text-center text-gray-500">
                  {searchTerm || selectedSecteur || selectedRayon
                    ? "Aucune catégorie trouvée pour ces filtres"
                    : "Aucune catégorie trouvée"}
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>

      {/* Pagination */}
      {totalPages > 1 && (
        <div className="flex justify-center items-center mt-6 space-x-2">
          <button
            onClick={() => paginate(currentPage - 1)}
            disabled={currentPage === 1}
            className={`px-3 py-2 rounded-md ${
              currentPage === 1
                ? "bg-gray-300 text-gray-500 cursor-not-allowed"
                : "bg-yellow-600 text-white hover:bg-yellow-700"
            }`}
          >
            Précédent
          </button>

          {Array.from({ length: totalPages }, (_, i) => i + 1).map((number) => (
            <button
              key={number}
              onClick={() => paginate(number)}
              className={`px-3 py-2 rounded-md ${
                currentPage === number
                  ? "bg-yellow-600 text-white"
                  : "bg-gray-200 text-gray-700 hover:bg-gray-300"
              }`}
            >
              {number}
            </button>
          ))}

          <button
            onClick={() => paginate(currentPage + 1)}
            disabled={currentPage === totalPages}
            className={`px-3 py-2 rounded-md ${
              currentPage === totalPages
                ? "bg-gray-300 text-gray-500 cursor-not-allowed"
                : "bg-yellow-600 text-white hover:bg-yellow-700"
            }`}
          >
            Suivant
          </button>
        </div>
      )}

      {/* Statistiques */}
      <div className="mt-4 text-sm text-gray-600">
        Affichage de {indexOfFirstItem + 1} à{" "}
        {Math.min(indexOfLastItem, filteredCategories.length)} sur{" "}
        {filteredCategories.length} catégorie(s)
        {(searchTerm || selectedSecteur || selectedRayon) &&
          ` (filtré de ${categories.length} au total)`}
      </div>
    </div>
  );
};

