import { AiFillEdit } from "react-icons/ai";
import { MdDelete } from "react-icons/md";
import { CategoryInfoType } from "../../constants/CategorieInfo";
import { useState } from "react";

const TABLE_HEADS = [
    "Catégorie",
    "Rayon associé",
    ""
  ] as const ;

  interface CategoryInfoList {
    categories: CategoryInfoType[];
    onEdit: (categorie: CategoryInfoType) => void;
    onDelete : (id :number)  => void;
  }

const TableCategorie: React.FC<CategoryInfoList> = ({ categories, onEdit, onDelete }) => {
 
   const [currentPage, setCurrentPage] = useState(1);
      const ITEMS_PER_PAGE = 12;
      const startIndex = (currentPage - 1) * ITEMS_PER_PAGE;
      const currentData = categories.slice(startIndex, startIndex + ITEMS_PER_PAGE);
    
      // Calculer le nombre total de pages
      const totalPages = Math.ceil(categories.length / ITEMS_PER_PAGE);
    
      const goToPage = ( pageNumber: number) => {
        if (pageNumber >= 1 && pageNumber <= totalPages) {
          setCurrentPage(pageNumber);
        }
      };


  
  return (
    <div>
    <div className="table-auto bg-white rounded-md p-3 my-3">
    <table className="w-full text-sm text-left rtl:text-right ">
      <thead className="text-xs text-yellow-500 bg-gray-100">
            <tr>
              {TABLE_HEADS.map((th, index) => (
                <th scope="col" className="px-2 py-3" key={index}>{th}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {currentData.map((categorie) => {
              return (
                <tr className="bg-white" key={categorie.id}>
                  <td className="p-2">{categorie.name}</td> 
                  <td className="p-2">{categorie.rayon_name}</td>                         
                  <td className="p-2 flex gap-2 justify-end">
                  <button className="flex gap-1 justify-center items-center text-yellow-600 bg-yellow-100 rounded-md hover:bg-gray-200 px-2 py-1 text-xs"
                   onClick={() => onEdit(categorie)} >
                    <AiFillEdit/>Editer
                    </button>
                    <button className="flex gap-1 justify-center items-center text-red-700 bg-red-100 rounded-md hover:bg-gray-200 px-2 py-1 text-xs"
                     onClick ={() => categorie.id && onDelete(categorie.id)}>
                    <MdDelete/>Effacer
                    </button>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
        {/* Pagination */}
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
              className={`px-3 py-1 rounded-md text-xs ${
                currentPage === page + 1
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
  )
}

export default TableCategorie