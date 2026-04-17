import { useEffect, useState } from 'react'
import { CategoryInfoType } from '../../constants/CategorieInfo';
import { RayonLoader } from '../../hooks/RayonLoader';
import { RayonInfoType } from '../../constants/RayonInfo';

interface FormCategoryProps {
 categoryToEdit: CategoryInfoType; // Rayon à éditer, optionnel pour réutilisation
  onSubmit: (data: { id: number; name: string; rayonId: string}) => void; // Fonction de soumission pour l'édition
}

const EditCategorie : React.FC<FormCategoryProps> =  ({ categoryToEdit, onSubmit  }) => {
const [nomCategorie, setNomCategorie] = useState(categoryToEdit?.name || '');
const [selectedCategorie, setSelectedCategorie] = useState(categoryToEdit?.rayon_name || '');
const [rayons, setRayons] = useState<RayonInfoType[]>([]);
    useEffect(() => {
        if (categoryToEdit) {
            setNomCategorie(categoryToEdit.name);
        }
      }, [categoryToEdit]);

    const handleEditSubmit = (e: React.FormEvent<HTMLFormElement>) => {
        e.preventDefault();
        if (nomCategorie.trim()) {
          onSubmit({ id: categoryToEdit!.id, name: nomCategorie.trim(), rayonId : selectedCategorie  });
        }
      };

      useEffect(() => {
        async function fetchRayons() {
          const data = await RayonLoader();
          setRayons(data.rayons);
        }
        fetchRayons();
      }, []);
      return (
        <form className="max-w-[400px] mx-auto p-5 rounded-[8px]" onSubmit={handleEditSubmit}>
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
           value={selectedCategorie}
           onChange={(e) => setSelectedCategorie(e.target.value)}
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
          <button 
          type="submit" 
          className={`
            w-full p-2 text-white border-none rounded-md cursor-pointer text-sm bg-yellow-600
          `}>
        Editer</button>
        </form>
      );
    }    
export default EditCategorie