import { useEffect, useState } from 'react'
import { RayonInfoType } from '../../constants/RayonInfo';

interface FormRayonProps {
 rayonToEdit: RayonInfoType; // Rayon à éditer, optionnel pour réutilisation
  onSubmit: (data: { id: number; name: string}) => void; // Fonction de soumission pour l'édition
}

const EditFormRayon : React.FC<FormRayonProps> =  ({ rayonToEdit, onSubmit  }) => {
const [nomRayon, setNomRayon] = useState(rayonToEdit?.name || '');
    useEffect(() => {
        if (rayonToEdit) {
          setNomRayon(rayonToEdit.name);
        }
      }, [rayonToEdit]);

    const handleEditSubmit = (e: React.FormEvent<HTMLFormElement>) => {
        e.preventDefault();
        if (nomRayon.trim()) {
          onSubmit({ id: rayonToEdit!.id, name: nomRayon.trim()});
        }
      };
      return (
        <form className="max-w-[400px] mx-auto p-5 rounded-[8px]" onSubmit={handleEditSubmit}>
          <div className="mb-4">
            <input
            className=' bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
              type="text"
              id="nomRayon" 
              value={nomRayon}
              onChange={(e) => setNomRayon(e.target.value)}
              placeholder="Entrez le nouveau nom du rayon"
              required
            />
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
export default EditFormRayon