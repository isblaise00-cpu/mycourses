import React, { useState } from 'react'
import { DeliveredType } from '../../constants/DelivereType';
import { AiFillEye } from 'react-icons/ai';

const TABLE_HEADS = [
  "#",
  "Nom",
  "E-mail",
  "Téléphone",
  "Adresse",
  "Engin",
  "Immatriculation",
  "Total",
  "Action",
];



interface PayProps {
  delivere: DeliveredType[];
  onView: (item: DeliveredType) => void;
}

const PaiementDelTable: React.FC<PayProps> = ({ delivere = [], onView }) => {
  const [currentPage, setCurrentPage] = useState(1);
  const ITEMS_PER_PAGE = 12;
  const startIndex = (currentPage - 1) * ITEMS_PER_PAGE;
  const currentData = delivere.slice(startIndex, startIndex + ITEMS_PER_PAGE);

  // Calculer le nombre total de pages
  const totalPages = Math.ceil(delivere.length / ITEMS_PER_PAGE);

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
            {currentData.map((item) => {
              return (
                <tr className="bg-white" key={item.id}>
                  <td className="p-2"><img className="rounded-lg" src={item.photo} alt="logo"  style={{ width: '40px', height: '40px' }}/></td>
                  <td className="p-2">{item.name}</td>
                  <td className="p-2">{item.email}</td>
                  <td className="p-2">{item.phone || "N/A"}</td>
                  <td className="p-2">{item.adresse}</td>
                  <td className="p-2">{item.modele}</td>
                  <td className="p-2">{item.imm}</td>
                  <td className="p-2 font-extrabold">{item.montant_total} F CFA</td>
                  <td className="p-2 flex gap-2">
                    <button className="flex gap-1 justify-end items-end border border-solid rounded-md hover:bg-gray-200 px-2 py-1 text-xs"
                      onClick={() => onView(item)}>
                      <AiFillEye size={16} />voir plus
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
    </div>
  );
};

export default PaiementDelTable