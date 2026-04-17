import { AiFillEdit } from "react-icons/ai";
import { MdDelete } from "react-icons/md";
import { ProductType } from "../../constants/productInfoType";
import { useState } from "react";


const TABLE_HEADS = [
  "image",
  "Nom",
  "Description",
  "Prix",
  "Rayon",
  "Catetgorie",
  "solde",
  "Stock Dispo",
  "Sécurité",
  "",
];

interface ProductListProps {
  products: ProductType[];
  onEdit: (product: ProductType) => void;
  onDelete: (id: number) => void;
}

const TableProduct: React.FC<ProductListProps> = ({ products, onEdit, onDelete }) => {

  const [currentPage, setCurrentPage] = useState(1);
  const ITEMS_PER_PAGE = 12;
  const startIndex = (currentPage - 1) * ITEMS_PER_PAGE;
  const currentData = products.slice(startIndex, startIndex + ITEMS_PER_PAGE);

  // Calculer le nombre total de pages
  const totalPages = Math.ceil(products.length / ITEMS_PER_PAGE);

  const goToPage = (pageNumber: number) => {
    if (pageNumber >= 1 && pageNumber <= totalPages) {
      setCurrentPage(pageNumber);
    }
  };
  console.log("table", products);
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
  {currentData && currentData.length > 0 ? (
    currentData.map((product) => (
      <tr className="bg-white text-xs" key={product.id}>
        <td className="p-2">
          <img
            className="w-8 h-8 rounded-lg"
            src={`data:image/png;base64,${product.photo_url}`}
            alt=""
          />
        </td>
        <td
          className="p-2 max-w-[100px] truncate overflow-hidden text-ellipsis"
          title={product.name}
        >
          {product.name}
        </td>
        <td
          className="p-2 max-w-[150px] truncate overflow-hidden text-ellipsis"
          title={product.description}
        >
          {product.description}
        </td>
        <td
          className="p-2 max-w-[100px] truncate overflow-hidden text-ellipsis"
          title={product.price}
        >
          <span
            className={
              product.isSolde === "oui" ? "line-through text-gray-500" : ""
            }
          >
            {product.price} F CFA
          </span>
        </td>
        <td
          className="p-2 max-w-[100px] truncate overflow-hidden text-ellipsis"
          title={product.rayonName}
        >
          {product.rayonName}
        </td>
        <td
          className="p-2 max-w-[100px] truncate overflow-hidden text-ellipsis"
          title={product.categorieName}
        >
          {product.categorieName}
        </td>
        <td
          className="p-2 max-w-[100px] truncate overflow-hidden text-ellipsis"
          title={product.newPrice}
        >
          {product.isSolde === "oui" ? (
            <div>
              <span className="text-green-700 bg-green-100 text-center p-1 text-xs rounded-md mx-2 block">
                En solde
              </span>
              <span className="text-red-500 text-xs text-center font-bold block">
                {product.newPrice} F CFA
              </span>
            </div>
          ) : (
            ""
          )}
        </td>
        <td
          className="p-2 max-w-[50px] truncate overflow-hidden text-ellipsis"
        >
          {product.stock}
        </td>
        <td
          className="p-2 max-w-[50px] truncate overflow-hidden text-ellipsis"
        >
          {product.securite}
        </td>
        <td className="p-2 flex gap-2">
          <button
            className="flex gap-1 justify-center items-center text-yellow-600 bg-yellow-100 rounded-md hover:bg-gray-200 px-2 py-1 text-xs"
            onClick={() => onEdit(product)}
          >
            <AiFillEdit />
            Editer
          </button>
          <button
            className="flex gap-1 justify-center items-center text-red-700 bg-red-100 rounded-md hover:bg-gray-200 px-2 py-1 text-xs"
            onClick={() => product.id && onDelete(product.id)}
          >
            <MdDelete />
            Effacer
          </button>
        </td>
      </tr>
    ))
  ) : (
    <tr>
      <td colSpan={TABLE_HEADS.length} className="text-center p-4">
        Aucun produit à afficher.
      </td>
    </tr>
  )}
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
  )
}

export default TableProduct