import { IoIosImage } from "react-icons/io"


interface TopPhotoProps {
  onOpenModal: () => void; 
}
const TopPhoto: React.FC<TopPhotoProps> = ({onOpenModal}) => {
     return (
        <div className="flex justify-between py-4">
        <h1 className="text-2xl font-bold">Phototèque produit</h1>
         <button
            className="flex items-center gap-1 bg-yellow-600 rounded-md hover:bg-yellow-700 px-3 py-1 text-white text-sm "
            type="button"
            onClick={onOpenModal}
          >
            <IoIosImage/>
            Ajouter
          </button>
      </div>
    )
}

export default TopPhoto