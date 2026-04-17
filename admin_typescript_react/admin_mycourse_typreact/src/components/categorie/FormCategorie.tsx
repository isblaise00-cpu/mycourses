import { useEffect, useState } from "react";
import { RayonLoader } from "../../hooks/RayonLoader";
import { RayonInfoType } from "../../constants/RayonInfo";


interface FormCategoryProps {
  onSubmit: (nomCategorie: string, selectedRayon: string) => void;
 
}

const FormCategorie: React.FC<FormCategoryProps>  = ({ onSubmit }) => {
    const [nomCategorie, setNomCategorie] = useState('');
    const [selectedRayon, setSelectedRayon] = useState('');
    const [rayons, setRayons] = useState<RayonInfoType[]>([]);

    const handleSubmit = (e: React.FormEvent) => {
      e.preventDefault();
      onSubmit(nomCategorie, selectedRayon);
      setNomCategorie('');
      setSelectedRayon('');
    };

    useEffect(() => {
      async function fetchRayons() {
        const data = await RayonLoader();
        setRayons(data.rayons);
      }
      fetchRayons();
    }, []);
  
   
    return (
      <form className="max-w-[400px] mx-auto p-5 rounded-[8px]" onSubmit={handleSubmit}>
        <div className="mb-4">
          <input
          className="bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none"
            type="text"
            id="nomCategorie"
            value={nomCategorie}
            onChange={(e) => setNomCategorie(e.target.value)}
            placeholder="Entrez le nom de la catégorie"
            required
          />
        </div>
        <div className="mb-4">
          <select
           className="bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none"
           id="rayonSelect"
           value={selectedRayon}
           onChange={(e) => setSelectedRayon(e.target.value)}
           required
         >
           <option value="">Sélectionnez un rayon</option>
           {rayons.map((rayon) => (
             <option key={rayon.id} value={rayon.id}>
               {rayon.name}
             </option>
           ))}
          </select>
        </div>
        <button type="submit"   className='
            w-full p-2 text-white border-none rounded-md cursor-pointer text-sm bg-yellow-600 hover:bg-yellow-700
          '>Ajouter la catégorie</button>
      </form>
    );
  };


export default FormCategorie