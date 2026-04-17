
import { AiFillEye } from "react-icons/ai";
import { OrderType } from "../../constants/orderInfoType";
import { useState } from "react";


const TABLE_HEADS = [
  "#",
  "Nom Client",
  "Telephone",
  "Produits",
  "Adresse ",
  "Date de commande",
  "Code de retrait",
  "Statut",
  "Traiter le",
  "Action",
];

interface CommandeProps {
  orders: OrderType[];
  onView: (order: OrderType) => void;
}

const TableCommande: React.FC<CommandeProps> = ({ orders, onView }) => {
  const [currentPage, setCurrentPage] = useState(1);
  const ITEMS_PER_PAGE = 12;
  const startIndex = (currentPage - 1) * ITEMS_PER_PAGE;
  const currentData = orders.slice(startIndex, startIndex + ITEMS_PER_PAGE);

  // Calculer le nombre total de pages
  const totalPages = Math.ceil(orders.length / ITEMS_PER_PAGE);

  const goToPage = (pageNumber: number) => {
    if (pageNumber >= 1 && pageNumber <= totalPages) {
      setCurrentPage(pageNumber);
    }
  };
  return (
    <div>
      <div className="table-auto bg-white rounded-md p-3 my-3">
        <table className="w-full text-sm text-left rtl:text-right ">
          <thead className="text-xs text-yellow-500 bg-gray-100 rounded-xl">
            <tr>
              {TABLE_HEADS.map((th, index) => (
                <th scope="col" className="px-2 py-3" key={index}>{th}</th>
              ))}
            </tr>
          </thead>
          <tbody className="text-xs">
            {currentData.map((order) => {
              return (
                <tr className="bg-white" key={order.id}>
                  <td className="p-2">{order.ref}</td>
                  <td className="p-2">{order.user.name}</td>
                  <td className="p-2">{order.user.phone}</td>
                  <td className="p-2">{order.products.length} produits</td>
                  <td className="p-2">{order.delivery_adresse}</td>
                  <td className="p-2">{new Date(order.created_at).toLocaleDateString()}</td>
                  <td className="p-2">{order.code_retrait}</td>
                  <td className="p-2">
                    {order.status === "Commande récupérer" ? (
                      <div>
                        <span className="text-green-700 bg-green-100 text-center p-1 text-xs rounded-md mx-2 block">
                          servie
                        </span>
                      </div>
                    ) : (
                      <div>
                        <span className="text-amber-600 bg-amber-100 text-center p-1 text-xs rounded-md mx-2 block">
                          En attente
                        </span>
                      </div>
                    )}
                                                        </td>
                  <td className="p-2 text-gray-600 text-xs"> {order.served_at ? new Date(order.served_at).toLocaleDateString() : " "}</td>
                  <td className="p-2 flex gap-2">
                    <button className="flex gap-1 justify-end items-end border border-solid  rounded-md hover:bg-gray-200 px-2 py-1 text-xs"
                      onClick={() => onView(order)}>
                      <AiFillEye />voir plus
                    </button>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>

      <div className="fixed bottom-0 right-0-0 flex justify-end items-center gap-2 py-4">
        <button
          className="px-3 py-1 bg-gray-200 rounded-md text-xs hover:bg-gray-300"
          onClick={() => goToPage(currentPage - 1)}
          disabled={currentPage === 1}
        >
          Précédent
        </button>
        {[...Array(totalPages).keys()].map((page) => (
          <button
            key={page}
            className={`px-3 py-1 rounded-md text-xs ${currentPage === page + 1
              ? "bg-yellow-600 text-white"
              : "bg-gray-200 hover:bg-gray-300"
              }`}
            onClick={() => goToPage(page + 1)}
          >
            {page + 1}
          </button>
        ))}
        <button
          className="px-3 py-1 bg-gray-200 rounded-md text-xs hover:bg-gray-300"
          onClick={() => goToPage(currentPage + 1)}
          disabled={currentPage === totalPages}
        >
          Suivant
        </button>
      </div>
    </div >
  );
}

export default TableCommande