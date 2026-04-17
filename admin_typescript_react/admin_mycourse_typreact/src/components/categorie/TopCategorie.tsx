import { IoIosAddCircle } from "react-icons/io";
import { FaFileCsv } from "react-icons/fa6";

interface TopCategorieProps {
  onOpenModal: () => void;
  onOpenCvsModal: () => void;
  onSearch: (query: string) => void;
}
const TopCategorie: React.FC<TopCategorieProps> = ({
  onOpenModal,
  onOpenCvsModal,
  onSearch,
}) => {
  const handleSearchChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    onSearch(e.target.value);
  };

  return (
    <div className="flex justify-between pb-4">
      <h1 className="text-2xl font-bold">Catégories</h1>
      <div className="flex gap-2">
        <div className="hidden md:flex">
          <input
            type="text"
            placeholder="Rechercher ici ..."
            className="bg-white px-4 py-2 text-xs rounded-lg focus:outline-0 focus:ring-2 focus:ring-yellow-600"
            onChange={handleSearchChange}
          />
        </div>
        <button
          className="flex items-center gap-1 bg-yellow-600 rounded-md hover:bg-yellow-700 px-3 py-1 text-white text-sm "
          type="button"
          onClick={onOpenModal}
        >
          <IoIosAddCircle />
          Ajouter
        </button>
        <button
          className="flex items-center gap-1 bg-yellow-600 rounded-md hover:bg-yellow-700 px-3 py-1 text-white text-sm "
          type="button"
          onClick={onOpenCvsModal}
        >
          <FaFileCsv />
          Importer
        </button>
      </div>
    </div>
  );
};

export default TopCategorie;
