import { useEffect, useRef, useState } from 'react'
import "react-datepicker/dist/react-datepicker.css";
import { RayonLoader } from '../../hooks/RayonLoader';
import { RayonInfoType } from '../../constants/RayonInfo';
import { CategoryInfoType } from '../../constants/CategorieInfo';
import { CategoryLoaderById } from '../../hooks/categorieByRayonLoader';
import { ProductType } from '../../constants/productInfoType';
import { FetchData } from '../../hooks/FetchData';
import { ImageInfoType } from '../../constants/imagesType';
import { ImageLoader } from '../../hooks/imageLoader';


interface ProductFormProps {
  onSubmit: (formData: FormData) => Promise<void>;
  initialProduct?: ProductType;
  isEditing?: boolean;
}

const FormProduct: React.FC<ProductFormProps> = ({ onSubmit, initialProduct, isEditing = false }) => {
  const [rayons, setRayons] = useState<RayonInfoType[]>([]);
  const [categories, setCategories] = useState<CategoryInfoType[]>([]);
  const [images , setImages] = useState<ImageInfoType[]>([]);
  const shopIdRef = useRef<number | null>(null);

  useEffect(() => {
    const fetchShopData = async () => {
        const shopData = await FetchData();
        if (shopData?.id) {
            shopIdRef.current = shopData.id; // Stocker dans la référence
            setProduct((prev) => ({
                ...prev,
                shopId: shopData.id,
            }));
        } else {
            console.error("Impossible de récupérer shopId");
        }
    };
    fetchShopData();
  }, []);


const [product, setProduct] = useState<ProductType>(initialProduct || {
          name: '',
          rayon:'',
          description: '',
          price: '',
          isSolde: 'non',
          newPrice: '',
          stock: '',
          securite: '',
          categorieId: 0,
          shopId: 0,
          photo_url: '',
});

      useEffect(() => {
        async function fetchRayons() {
          const data = await RayonLoader();
          setRayons(data.rayons);
          console.log("les rayons",data.rayons)
        }
        fetchRayons();
      }, []);

      const handleRayonChange = async (rayonId: number) => {
        setProduct({ ...product, rayon: rayonId.toString(), });  // Mettre à jour l'état du rayon sélectionné
    
        if (rayonId) {
          try {
              const data = await CategoryLoaderById(rayonId);
              if (data && data.categories) { // Vérification explicite
                  setCategories(data.categories); // Met à jour les catégories
              } else {
                  console.error("Les catégories n'ont pas pu être chargées.");
                  setCategories([]);
              }
          } catch (error) {
              console.error('Erreur lors du chargement des catégories:', error);
              setCategories([]);
          }
      } else {
          setCategories([]); // Réinitialise les catégories si aucun rayon n'est sélectionné
      }
      };
    
      const fileInputRef = useRef<HTMLInputElement>(null);

      const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement| HTMLTextAreaElement>) => {
        const { name, value } = e.target;
    
        setProduct(prevProduct => {
            if (name === 'newPrice') {
                const newPriceValue = value.trim() === '' ? '0' : value;
                return {
                    ...prevProduct,
                    [name]: newPriceValue,
                    isSolde: newPriceValue === '0' ? 'non' : 'oui'
                };
            }
            
            return {
                ...prevProduct,
                [name]: name === "categorie" ? Number(value) : value,
                isSolde: prevProduct.newPrice && prevProduct.newPrice !== '0' ? 'oui' : 'non'
            };
        });
    };


    useEffect(() => { 
        const fetchImages = async () => {
            const data = await ImageLoader();
            setImages(data.images);
        };
        fetchImages();
    }
    , []);
    
    const handleSubmit = async (e: React.FormEvent) => {
      e.preventDefault();
     
      const productToSubmit = { ...product };
      
    
      if (productToSubmit.isSolde === 'non') {
          productToSubmit.newPrice = '0';
      }
      
      const formData = new FormData();
      
     
      (Object.keys(productToSubmit) as Array<keyof typeof productToSubmit>).forEach((key) => {
          if (productToSubmit[key] !== null && productToSubmit[key] !== '') {
              formData.append(key, productToSubmit[key] as string | Blob);
          }
      });
      
      await onSubmit(formData);
        
  if (!isEditing) {
      // Reset form only if we're not editing
      setProduct((prev) => ({
                name: '',
                description: '',
                price: '',
                isSolde: 'non',
                newPrice: '',
                rayon:'',
                stock: '',
                securite: '',
                categorieId: 0,
                shopId: shopIdRef.current || prev.shopId,
                photo_url: '',
            }));
      
      if (fileInputRef.current) {
          fileInputRef.current.value = '';
      }
  }
      };
    
  return (
    <form className="max-w-[400px] mx-auto p-5 rounded-[8px]" onSubmit={handleSubmit} encType="multipart/form-data">
      <div className="mb-2">
        <input
        className='bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
        placeholder="Entrez le nom du produit"
          type="text"
          id="name"
          name="name"
          value={product.name}
          onChange={handleChange}
          required
        />
      </div>
     
      <div className="mb-2">
        <input
        className='bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
        placeholder="Entrez le prix du produit"
          type="number"
          id="price"
          name="price"
          value={product.price}
          onChange={handleChange}
          step="0.01"
          min="0"
          required
        />
      </div>
      <div className="mb-2">
        <select
        className='bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
          id="rayonId"
          name="rayonId"
          value={product.rayon}
          onChange={(e) => handleRayonChange(Number (e.target.value))}  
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

      <div className="mb-2">
        <select
        className='bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
          id="categorieId"
          name="categorieId"
          value={product.categorieId}
          onChange={handleChange}
          required
        >
          <option value="">Sélectionnez une catégorie</option>
          {categories.map((categorie) => (
            <option key = {categorie.id} value ={categorie.id}>
              {categorie.name}
            </option>
           ))}
        </select>
      </div>
      <div className="mb-2">
        <input
        className='bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
        placeholder="Votre stock disponible"
          type="number"
          id="stock"
          name="stock"
          value={product.stock}
          onChange={handleChange}
          required
        />
      </div>
      <div className="mb-2">
        <input
        className='bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
        placeholder="Stock de sécurité"
          type="number"
          id="securite"
          name="securite"
          value={product.securite}
          onChange={handleChange}
          required
        />
      </div>
    
      <div className="mb-2">
        <textarea
        className='bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
        placeholder="Entrez la description du produit"
          id="description"
          name="description"
          value={product.description}
          onChange={handleChange}
          required
        />
      </div>
      <div className="mb-2">
      <select
        className='bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
          id="photo"
          name="photo"
          onChange={handleChange}
          required
        >
          <option value="">Sélectionnez une image</option>
          {images.map((image) => (
            <option key = {image.id} value ={image.id}>
              {image.name}
            </option>

            ))}
        </select>
        {product.photo && (
          <div className="mt-4">
            <img
              src={`data:image/png;base64,${images.find((image) => image.id === Number(product.photo))?.data}`}
              alt="Selected"
              className="w-32 h-32 object-contain  rounded-3xl border border-amber-600 py-3"
            />
          </div>
        )}
        
      </div>
      <hr />
      <p className='my-4 text-xs text-gray-500'>Si cet produit est en promotion veuillez fournir le nouveau prix de la promotion (Optionnel)</p>
      <div className="mb-2">
        <input
        className='bg-gray-100 px-3 py-2 rounded-md w-full text-sm focus:ring-2 focus:ring-yellow-500 focus:outline-none'
        placeholder="Nouveau prix du produit"
          type="number"
          id="newPrice"
          name="newPrice"
          value={product.newPrice}
          onChange={handleChange}
          step="0.01"
          min="0"
        />
      </div>
      {isEditing ? (
  <button type="submit" className='
        w-full p-2 text-white border-none rounded-md cursor-pointer text-sm bg-yellow-600 hover:bg-yellow-700
      '>Éditer</button>
) : (
  <button type="submit" className='
        w-full p-2 text-white border-none rounded-md cursor-pointer text-sm bg-yellow-600 hover:bg-yellow-700
      '>Ajouter</button>
)}

    </form>
  );
};

export default FormProduct