import React, { useState, useRef } from 'react';
import { AiOutlineClose, AiOutlineUpload } from 'react-icons/ai';
import { FaMoneyBillWave, FaRegStickyNote, FaFileImage } from 'react-icons/fa';
import { ShopType } from '../../constants/shopType';

interface PaymentConfirmationModalProps {
  shop: ShopType;
  startDate: string; // Date de début au format YYYY-MM-DD
  endDate: string; // Date de fin au format YYYY-MM-DD
  totalAmount: number;
  onClose: () => void;
  onConfirm: (data: { 
    shop_id: number, 
    montant: number, 
    date_debut: string, 
    date_fin: string, 
    methode_paiement: string, 
    commentaire: string,
    preuve_paiement: File | null
  }) => void;
}

const PaymentConfirmationModal: React.FC<PaymentConfirmationModalProps> = ({ 
  shop, 
  startDate, 
  endDate, 
  totalAmount, 
  onClose, 
  onConfirm 
}) => {
  const [methodePaiement, setMethodePaiement] = useState('Mobile Money');
  const [commentaire, setCommentaire] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [preuvePaiement, setPreuvePaiement] = useState<File | null>(null);
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);
  const fileInputRef = useRef<HTMLInputElement>(null);
  
  const handleImageChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0] || null;
    
    if (file) {
      // Vérification du type de fichier
      if (!file.type.startsWith('image/')) {
        alert('Veuillez sélectionner une image valide');
        return;
      }
      
      // Vérification de la taille (limité à 5MB)
      if (file.size > 10 * 1024 * 1024) {
        alert('L\'image est trop volumineuse (max: 10MB)');
        return;
      }
      
      setPreuvePaiement(file);
      
      // Créer un aperçu de l'image
      const reader = new FileReader();
      reader.onload = () => {
        setPreviewUrl(reader.result as string);
      };
      reader.readAsDataURL(file);
    }
  };
  
  const handleBrowseClick = () => {
    fileInputRef.current?.click();
  };
  
  const handleRemoveImage = () => {
    setPreuvePaiement(null);
    setPreviewUrl(null);
    if (fileInputRef.current) {
      fileInputRef.current.value = '';
    }
  };
  
  const handleSubmit = async () => {
    if (isSubmitting) return;
    
    if (methodePaiement !== 'Espèces' && !preuvePaiement) {
      alert('Veuillez fournir une preuve de paiement');
      return;
    }
    
    setIsSubmitting(true);
    
    try {
      await onConfirm({
        shop_id: shop.id,
        montant: totalAmount,
        date_debut: startDate,
        date_fin: endDate,
        methode_paiement: methodePaiement,
        commentaire: commentaire,
        preuve_paiement: preuvePaiement
      });
    } catch (error) {
      console.error('Erreur lors du paiement', error);
      alert('Une erreur est survenue lors du paiement');
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-lg shadow-xl w-full max-w-md">
        <div className="p-4 border-b flex justify-between items-center">
          <h2 className="font-bold text-lg">Confirmation de paiement</h2>
          <button 
            onClick={onClose}
            className="p-2 hover:bg-gray-100 rounded-full"
          >
            <AiOutlineClose size={20} />
          </button>
        </div>

        <div className="p-4">
          <div className="bg-yellow-50 p-3 rounded-lg mb-4">
            <div className="flex justify-between items-center">
              <h3 className="font-bold text-sm">Détails du paiement</h3>
              <span className="font-bold text-yellow-600">{totalAmount} FCFA</span>
            </div>
            <p className="text-sm text-gray-600 mt-2">
              {shop.store_name} - Période: {new Date(startDate).toLocaleDateString('fr-FR')} au {new Date(endDate).toLocaleDateString('fr-FR')}
            </p>
          </div>

          <div className="space-y-4">
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-1">
                <div className="flex items-center">
                  <FaMoneyBillWave className="mr-2" />
                  Moyen de paiement
                </div>
              </label>
              <select
                value={methodePaiement}
                onChange={(e) => setMethodePaiement(e.target.value)}
                className="w-full p-2 border rounded-md focus:ring-2 focus:ring-yellow-500 focus:border-yellow-500"
              >
                <option value="Virement bancaire">Virement</option>
                <option value="Espèces">Espèces</option>
                <option value="Mobile Money">Mobile Money</option>
                <option value="Carte bancaire">Autre</option>
              </select>
            </div>
            
            {methodePaiement !== 'Espèces' && (
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">
                  <div className="flex items-center">
                    <FaFileImage className="mr-2" />
                    Preuve de paiement
                  </div>
                </label>
                
                <input
                  type="file"
                  ref={fileInputRef}
                  onChange={handleImageChange}
                  accept="image/*"
                  className="hidden"
                />
                
                {!previewUrl ? (
                  <div 
                    onClick={handleBrowseClick}
                    className="border-2 border-dashed border-gray-300 rounded-md p-6 flex flex-col items-center justify-center cursor-pointer hover:border-yellow-500"
                  >
                    <AiOutlineUpload size={30} className="text-gray-400 mb-2" />
                    <p className="text-sm text-gray-500">Cliquez pour ajouter une preuve de paiement</p>
                    <p className="text-xs text-gray-400 mt-1">JPG, PNG, GIF (max 10MB)</p>
                  </div>
                ) : (
                  <div className="relative border rounded-md overflow-hidden">
                    <img 
                      src={previewUrl} 
                      alt="Preuve de paiement" 
                      className="w-full h-40 object-cover"
                    />
                    <button
                      onClick={handleRemoveImage}
                      className="absolute top-2 right-2 bg-red-500 text-white p-1 rounded-full"
                    >
                      <AiOutlineClose size={16} />
                    </button>
                  </div>
                )}
              </div>
            )}
            
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-1">
                <div className="flex items-center">
                  <FaRegStickyNote className="mr-2" />
                  Notes / Commentaire (optionnel)
                </div>
              </label>
              <textarea
                value={commentaire}
                onChange={(e) => setCommentaire(e.target.value)}
                rows={3}
                className="w-full p-2 border rounded-md focus:ring-2 focus:ring-yellow-500 focus:border-yellow-500"
                placeholder="Ajoutez vos notes concernant ce paiement..."
              ></textarea>
            </div>
          </div>
        </div>

        <div className="p-4 border-t flex justify-end space-x-3">
          <button
            onClick={onClose}
            className="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-100"
          >
            Annuler
          </button>
          <button
            onClick={handleSubmit}
            disabled={isSubmitting}
            className={`px-4 py-2 rounded-md bg-green-500 text-white ${isSubmitting ? 'opacity-70 cursor-not-allowed' : 'hover:bg-green-600'}`}
          >
            {isSubmitting ? 'Traitement...' : 'Confirmer le paiement'}
          </button>
        </div>
      </div>
    </div>
  );
};

export default PaymentConfirmationModal;