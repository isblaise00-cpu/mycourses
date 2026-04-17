import { useState } from 'react';
import { userType } from '../../constants/userType';
import { MdEdit } from 'react-icons/md';



interface UserTableProps {
    users: userType[];
    onView: (user: userType) => void;

  }

const UserTable  = ({ users, onView,  }: UserTableProps) => {
  const [currentPage, setCurrentPage] = useState(1);
  const [searchTerm, setSearchTerm] = useState("");
  const itemsPerPage = 10;

  const filteredUsers = users.filter(
    (users) =>
      users.name.toLowerCase().includes(searchTerm.toLowerCase()) 
  );
  const indexOfLastItem = currentPage * itemsPerPage;
  const indexOfFirstItem = indexOfLastItem - itemsPerPage;
  const currentUsers = filteredUsers.slice(indexOfFirstItem, indexOfLastItem);
  const totalPages = Math.ceil(filteredUsers.length / itemsPerPage);



  const paginate = (pageNumber: number) => setCurrentPage(pageNumber);

  return (
    <div className="bg-white p-4 rounded-lg shadow">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center mb-4 gap-4">
        <h2 className="text-xl font-semibold text-gray-800">
          Gestion des Admins
        </h2>
      </div>

      {/* Barre de recherche */}
      <div className="mb-4">
        <input
          type="text"
          placeholder="Rechercher par nom de rayon ou secteur..."
          value={searchTerm}
          onChange={(e) => {
            setSearchTerm(e.target.value);
            setCurrentPage(1); // Reset à la première page lors d'une recherche
          }}
          className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-yellow-500 focus:border-transparent"
        />
      </div>

      <div className="overflow-x-auto">
        <table className="w-full table-auto">
          <thead>
            <tr className="bg-gray-50">
              <th className="px-4 py-3 text-left text-xs font-bold text-black uppercase tracking-wider">
                Nom
              </th>
              <th className="px-4 py-3 text-left text-xs ffont-bold text-black uppercase tracking-wider">
                Email
              </th>
              <th className="px-4 py-3 text-left text-xs font-bold text-black uppercase tracking-wider">
                Téléphone
              </th>
              <th className="px-4 py-3 text-left text-xs font-bold text-black uppercase tracking-wider">
                Adresse
              </th>
              <th className="px-4 py-3 text-left text-xs font-bold text-black uppercase tracking-wider">
                Rôle
              </th>
              <th className="px-4 py-3 text-left text-xs ffont-bold text-black uppercase tracking-wider">
                Actions
              </th>
            </tr>
          </thead>
          <tbody className="bg-white ">
            {currentUsers.length > 0 ? (
              currentUsers.map((user) => (
                <tr key={user.id} className="hover:bg-gray-50">
                  <td className="px-4 py-2 whitespace-nowrap">
                    <div className="text-sm font-medium text-gray-900">
                      {user.name}
                    </div>
                  </td>
                  <td className="px-4 py-2 whitespace-nowrap">
                    <div className="text-sm text-gray-600">
                      <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-sm font-medium text-gray-500">
                        {user.email}
                      </span>
                    </div>
                  </td>
                  <td className="px-4 py-2 whitespace-nowrap">
                    <div className="text-sm text-gray-500">
                      {user.phone}
                    </div>
                  </td>
                  <td className="px-4 py-2 whitespace-nowrap">
                    <div className="text-sm text-gray-600">
                      <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-sm font-medium text-gray-500">
                        {user.adresse}
                      </span>
                    </div>
                  </td>
                  <td className="px-4 py-2 whitespace-nowrap">
  <div className="text-sm text-gray-600">
  <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${
  user.role === 'super-admin'
    ? 'bg-red-100 text-red-800' 
    : user.role === 'admin'
    ? 'bg-green-100 text-green-800'
    : 'bg-blue-100 text-blue-800'
}`}>
  {user.role === 'super-admin'
    ? 'Super Admin'
    : user.role === 'admin'
    ? 'Admin'
    : 'Utilisateur'}
</span>

  </div>
</td>
                  <td className="px-4 py-2 whitespace-nowrap text-sm font-medium">
                    <div className="flex space-x-2">
                      <button
                        onClick={() => onView(user)}
                        className="text-white bg-yellow-600 p-2 rounded-full hover:bg-yellow-00 transition-colors"
                        title="Modifier"
                      >
                        <MdEdit size={18} />
                      
                      </button>
                    
                    </div>
                  </td>
                </tr>
              ))
            ) : (
              <tr>
                <td colSpan={4} className="px-4 py-8 text-center text-gray-500">
                  {searchTerm
                    ? "Aucun utilisateur trouvé pour cette recherche"
                    : "Aucun utilisateur trouvé"}
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>

      {/* Pagination */}
      {totalPages > 1 && (
        <div className="flex justify-end items-end mt-16 space-x-2">
          <button
            onClick={() => paginate(currentPage - 1)}
            disabled={currentPage === 1}
            className={`px-2 py-1 rounded-md text-sm ${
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
              className={`px-2 py-1 rounded-md text-sm ${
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
            className={`px-2 py-1 rounded-md text-sm ${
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
        {Math.min(indexOfLastItem, filteredUsers.length)} sur{" "}
        {filteredUsers.length} utilisateur(s)
        {searchTerm && ` (filtré de ${users.length} au total)`}
      </div>
    </div>
  );
};


export default UserTable