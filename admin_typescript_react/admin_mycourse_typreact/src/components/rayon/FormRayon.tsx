import { useState } from 'react'

interface Rayon {
  id?: number;
  name: string;
  shopId: number;
}

interface FormRayonProps {
  onSubmit: (data: Omit<Rayon, 'id'>) => Promise<void>;
  shopId: number;
  onSuccess?: () => void;
}

const FormRayon : React.FC<FormRayonProps> =  ({ onSubmit, shopId, onSuccess  }) => {
    const [nomRayon, setNomRayon] = useState('');
    const [isSubmitting, setIsSubmitting] = useState(false);
    const [error, setError] = useState<string | null>(null);

    const handleSubmit = async (e : React.FormEvent<HTMLFormElement>) => {
        e.preventDefault();
        setError(null);
    
    if (!nomRayon.trim()) {
      setError('Le nom du rayon est requis');
      return;
    }

    try {
      setIsSubmitting(true);
      await onSubmit({
        name: nomRayon.trim(),
        shopId: shopId
      });
      setNomRayon('');
      onSuccess?.();
    } catch (err:any) {
      if (err?.status === 409) {
        setError("Cet rayon existe déjà.");
      } else {
        setError(err instanceof Error ? err.message : "Une erreur est survenue");
      }
    } finally {
      setIsSubmitting(false);
    }
  

      };
      return (
        <form className="max-w-[400px] mx-auto p-5 rounded-[8px]" onSubmit={handleSubmit}>
          <div className="mb-4">
            <input
            className=' bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
              type="text"
              id="nomRayon" 
              value={nomRayon}
              onChange={(e) => setNomRayon(e.target.value)}
              placeholder="Entrez le nom du rayon"
              disabled={isSubmitting}
              required
            />
              {error && (
                <div className="mt-1 text-xs text-red-600 ">
              {error}
        </div> )}
          </div>

          <button 
          type="submit" 
          disabled={isSubmitting}
          className={`
            w-full p-2 text-white border-none rounded-md cursor-pointer text-sm
            ${isSubmitting 
              ? 'bg-yellow-400 cursor-not-allowed' 
              : 'bg-yellow-600 hover:bg-yellow-700'
            }
          `}>
         {isSubmitting ? 'Ajout en cours...' : 'Ajouter'}</button>
        </form>
      );
    }    
export default FormRayon