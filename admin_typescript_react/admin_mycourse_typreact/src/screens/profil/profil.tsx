import React, { useState, useRef } from 'react';
import { useLoaderData, useNavigate } from 'react-router-dom';
import { 
  FiCamera, 
  FiUser, 
  FiMail, 
  FiPhone, 
  FiMapPin, 
  FiLock, 
  FiEye, 
  FiEyeOff,
  FiSave,
  FiEdit3,
  FiCheck,
  FiX,
  FiAlertTriangle,
  FiTrash2
} from 'react-icons/fi';
import {  } from 'react-icons/hi';
import { FaShop } from 'react-icons/fa6';
import { shopInfoType } from '../../constants/ShopInfo';
import { BsWhatsapp } from 'react-icons/bs';
import { AUTH_URL } from '../../constants/uri';
import { FetchData } from '../../hooks/FetchData';
import { toast } from 'sonner';


const ProfilePage = () => {
const initialShopInfo = useLoaderData() as shopInfoType;
const [shopInfo, setShopInfo] = useState<shopInfoType>(initialShopInfo);
  const navigate = useNavigate();
  const fileInputRef = useRef<HTMLInputElement>(null);

  // États pour la gestion des formulaires
  const [isEditing, setIsEditing] = useState(false);
  const [showPasswordForm, setShowPasswordForm] = useState(false);
  const [showCurrentPassword, setShowCurrentPassword] = useState(false);
  const [showNewPassword, setShowNewPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const [isUploading, setIsUploading] = useState(false);
   const [showDeleteConfirm, setShowDeleteConfirm] = useState(false);

  // États pour les données du formulaire
  const [formData, setFormData] = useState({
    store_name: shopInfo?.store_name || '',
    name : shopInfo?.name || '',
    email: shopInfo?.email || '',
    phone: shopInfo?.phone || '',
    address: shopInfo?.adresse || '',
    description: shopInfo?.description || ''
  });

  const [passwordData, setPasswordData] = useState({
    currentPassword: '',
    newPassword: '',
    confirmPassword: ''
  });

  const [previewImage, setPreviewImage] = useState<string | null>(null);

  // Gestion des changements dans le formulaire principal
  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => {
    const { name, value } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: value
    }));
  };

  // Gestion des changements de mot de passe
  const handlePasswordChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const { name, value } = e.target;
    setPasswordData(prev => ({
      ...prev,
      [name]: value
    }));
  };


const handleImageChange = (e: React.ChangeEvent<HTMLInputElement>) => {
  const file = e.target.files?.[0];
  if (file) {
    // Vérifier le type de fichier
    if (!file.type.startsWith('image/')) {
      alert('Veuillez sélectionner un fichier image valide');
      return;
    }
        
    // Vérifier la taille (max 5MB)
    if (file.size > 5 * 1024 * 1024) {
      alert('La taille de l\'image ne doit pas dépasser 5MB');
      return;
    }
        
    // Créer un aperçu de l'image
    const reader = new FileReader();
    reader.onload = (e) => {
      setPreviewImage(e.target?.result as string);
    };
    reader.readAsDataURL(file);
  }
};

 const handleImageUpload = async () => {
  if (!fileInputRef.current?.files?.[0] || !shopInfo.id) {
    alert('Veuillez sélectionner une image');
    return;
  }
  
  setIsUploading(true);
  try {
    const formDataUpload = new FormData();
    formDataUpload.append('profilePhoto', fileInputRef.current.files[0]);
    
    const response = await fetch(`${AUTH_URL}/updateLogo/${shopInfo.id}`, {
      method: 'PUT',
      body: formDataUpload,
      headers: {
        // Ajoutez ici vos headers d'authentification si nécessaire
        // 'Authorization': `Bearer ${token}`,
      },
    });

    if (!response.ok) {
      const errorData = await response.json();
      throw new Error(errorData.message || 'Erreur lors de l\'upload');
    }

    const result = await response.json();
    
    if (result.success) {
       toast.success('Photo de profil mise à jour avec succès !');
        if (result.newImageUrl) {
        setShopInfo(prev => ({ ...prev, logo: result.newImageUrl }));
      } else if (previewImage) {
        setShopInfo(prev => ({ ...prev, logo: previewImage }));
      }
      
      setPreviewImage(null);
      
      // Optionnel: rafraîchir les données depuis le serveur
      await FetchData();
            
      if (fileInputRef.current) {
        fileInputRef.current.value = '';
      }
    } else {
      throw new Error(result.message || 'Erreur lors de l\'upload');
    }
    
  } catch (error) {
    console.error('Erreur lors de l\'upload:', error);
    toast.error(`Erreur lors de l'upload: ${error instanceof Error ? error.message : 'Erreur inconnue'}`);
  } finally {
    setIsUploading(false);
  }
};


 const handleSaveProfile = async () => {
  if (!shopInfo.id) {
    alert('ID du magasin manquant');
    return;
  }

  try {
    const updateData = {
      name: formData.name, // Adaptation du nom selon votre schéma DB
      phone: formData.phone,
      store_name: formData.store_name,
      adresse: formData.address,
      // Ajoutez d'autres champs si nécessaire
    };

    const response = await fetch(`${AUTH_URL}/updateshopData/${shopInfo.id}`, {
      method: 'PUT',
      headers: {
        'Content-Type': 'application/json',
        // Ajoutez ici vos headers d'authentification si nécessaire
        // 'Authorization': `Bearer ${token}`,
      },
      body: JSON.stringify(updateData),
    });

    if (!response.ok) {
      const errorData = await response.json();
      throw new Error(errorData.message || 'Erreur lors de la sauvegarde');
    }

    const result = await response.json();
    
    if (result.success) {
      toast.success('Profil sauvegardé avec succès !');
      setIsEditing(false);
      await FetchData();
    } else {
      throw new Error(result.message || 'Erreur lors de la sauvegarde');
    }
    
  } catch (error) {
    console.error('Erreur lors de la sauvegarde:', error);
    toast.error(`Erreur lors de la sauvegarde: ${error instanceof Error ? error.message : 'Erreur inconnue'}`);
  }
};

 const handlePasswordSubmit = async () => {
  if (!shopInfo.id) {
    alert('ID du magasin manquant');
    return;
  }

  // Validations côté client
  if (!passwordData.currentPassword || !passwordData.newPassword || !passwordData.confirmPassword) {
    alert('Tous les champs sont requis');
    return;
  }

  if (passwordData.newPassword !== passwordData.confirmPassword) {
    toast.error('Les nouveaux mots de passe ne correspondent pas');
    return;
  }

  if (passwordData.newPassword.length < 6) {
    toast.error('Le nouveau mot de passe doit contenir au moins 6 caractères');
    return;
  }

  try {
    const response = await fetch(`${AUTH_URL}/change_password/${shopInfo.id}`, {
      method: 'PUT',
      headers: {
        'Content-Type': 'application/json',
        // Ajoutez ici vos headers d'authentification si nécessaire
        // 'Authorization': `Bearer ${token}`,
      },
      body: JSON.stringify({
        currentPassword: passwordData.currentPassword,
        newPassword: passwordData.newPassword,
        confirmPassword: passwordData.confirmPassword,
      }),
    });

    if (!response.ok) {
      const errorData = await response.json();
      throw new Error(errorData.message || 'Erreur lors du changement de mot de passe');
    }

    const result = await response.json();
    
    if (result.success) {
      toast.success('Mot de passe changé avec succès !');
      setPasswordData({ currentPassword: '', newPassword: '', confirmPassword: '' });
      setShowPasswordForm(false);
    } else {
      throw new Error(result.message || 'Erreur lors du changement de mot de passe');
    }
    
  } catch (error) {
    console.error('Erreur lors du changement de mot de passe:', error);
    alert(`Erreur: ${error instanceof Error ? error.message : 'Erreur inconnue'}`);
  }
};

  const handleDeleteAccount = async () => {
  if (!shopInfo) {
    alert('ID du magasin manquant');
    return;
  }

  const confirmDelete = window.confirm(
    'Êtes-vous sûr de vouloir supprimer votre compte ? Cette action est irréversible.'
  );
  
  if (!confirmDelete) return;

  try {
    const response = await fetch(`${AUTH_URL}/shop_delete/${shopInfo.id}`, {
      method: 'DELETE',
      headers: {
        // Ajoutez ici vos headers d'authentification si nécessaire
        // 'Authorization': `Bearer ${token}`,
      },
    });

    if (!response.ok) {
      const errorData = await response.json();
      throw new Error(errorData.message || 'Erreur lors de la suppression');
    }

    const result = await response.json();
    
    if (result.success) {
      alert('Compte supprimé avec succès');
      // Nettoyer le localStorage/sessionStorage si nécessaire
      // localStorage.removeItem('shopToken');
      navigate('/login');
    } else {
      throw new Error(result.message || 'Erreur lors de la suppression');
    }
    
  } catch (error) {
    console.error('Erreur lors de la suppression:', error);
    alert(`Erreur lors de la suppression: ${error instanceof Error ? error.message : 'Erreur inconnue'}`);
  }
};
  const handleContactAdmin = (type: 'whatsapp' | 'phone') => {
    switch (type) {
      case 'whatsapp':
        window.open('https://wa.me/22676260701?text=Bonjour, j\'ai besoin d\'aide concernant mon compte', '_blank');
        break;
      case 'phone':
        window.location.href = 'tel:+33123456789';
        break;
    }
  };
  
  return (
    <div className="p-5">
      <div className="mb-8">
        <h1 className="text-2xl font-bold">Gestion du profil</h1>
        <p className="text-gray-600 mt-2 text-sm">Gérez vos informations personnelles et paramètres de sécurité</p>
      </div>
      
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
        {/* Sidebar - Photo, infos rapides et zone de danger */}
        <div className="lg:col-span-1 space-y-6">
          {/* Photo de profil et infos rapides */}
          <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
            {/* Photo de profil */}
            <div className="text-center mb-6">
              <div className="relative inline-block">
                <img
                 src={previewImage || shopInfo?.logo}
                  alt="Profile"
                  className="w-32 h-32 rounded-full border-4 border-yellow-400 object-cover"
                />
                <button
                  onClick={() => fileInputRef.current?.click()}
                  className="absolute bottom-2 right-2 bg-yellow-600 hover:bg-yellow-700 text-white p-2 rounded-full shadow-lg transition-colors"
                >
                  <FiCamera size={16} />
                </button>
                <input
                  type="file"
                  ref={fileInputRef}
                  onChange={handleImageChange}
                  accept="image/*"
                  className="hidden"
                />
              </div>
              
              {previewImage && (
                <div className="mt-4 flex space-x-2 justify-center">
                  <button
                    onClick={handleImageUpload}
                    disabled={isUploading}
                    className="bg-green-600 hover:bg-green-700 text-white px-4 py-2 rounded-lg text-sm flex items-center space-x-2 disabled:opacity-50"
                  >
                    {isUploading ? (
                      <>
                        <div className="animate-spin rounded-full h-4 w-4 border-2 border-white border-t-transparent"></div>
                        <span>Upload...</span>
                      </>
                    ) : (
                      <>
                        <FiCheck size={14} />
                        <span>Confirmer</span>
                      </>
                    )}
                  </button>
                  <button
                    onClick={() => setPreviewImage(null)}
                    className="bg-gray-500 hover:bg-gray-600 text-white px-4 py-2 rounded-lg text-sm flex items-center space-x-2"
                  >
                    <FiX size={14} />
                    <span>Annuler</span>
                  </button>
                </div>
              )}
            </div>

            {/* Infos rapides */}
            <div className="space-y-4">
              <div className="flex items-center space-x-3 text-gray-600 text-sm">
                <FaShop size={16} className="text-yellow-600" />
                <span className="font-medium">{shopInfo?.store_name}</span>
              </div>
              <div className="flex items-center space-x-3 text-gray-600 text-sm">
                <FiMail size={16} className="text-blue-600" />
                <span>{shopInfo?.email}</span>
              </div>
              <div className="flex items-center space-x-3 text-gray-600 text-sm">
                <FiPhone size={16} className="text-green-600" />
                <span>{shopInfo?.phone}</span>
              </div>
              {shopInfo?.created_at && (
                <div className="pt-4 border-t border-gray-200">
                  <p className="text-sm text-gray-500">
                    Membre depuis {new Date(shopInfo.created_at).toLocaleDateString('fr-FR')}
                  </p>
                </div>
              )}
            </div>
          </div>

          {/* Paramètres du compte - Contact et Suppression */}
          <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
            <h2 className="text-lg font-semibold text-gray-900 mb-6">Assistance</h2>
            
            {/* Section Contact Administrateurs */}
            <div className="mb-3">
              <div className="space-y-3">
                 <button
                  onClick={() => handleContactAdmin('whatsapp')}
                  className="w-full flex items-center space-x-3 p-3 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors text-left"
                >
                  <BsWhatsapp className="text-green-500" size={20} />
                  <div>
                    <p className="font-medium text-sm text-gray-800">WhatsApp</p>
                    <p className="text-sm font-bold text-gray-600">+226 76 26 07 01</p>
                  </div>
                </button>
                
                <button
                  onClick={() => handleContactAdmin('phone')}
                  className="w-full flex items-center space-x-3 p-3 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors text-left"
                >
                  <FiPhone className="text-green-600" size={20} />
                  <div>
                    <p className="font-medium text-sm text-gray-800">Téléphone</p>
                    <p className="text-sm font-bold text-gray-600">+226 76 26 07 01</p>
                  </div>
                </button>
              </div>
            </div>

            {/* Section Suppression de compte */}
            <div className="border-t border-gray-200 pt-6">
              <h3 className="text-sm font-medium text-red-600 mb-4 flex items-center space-x-2">
                <FiAlertTriangle size={18} />
                <span>Zone de danger</span>
              </h3>
              
              {!showDeleteConfirm ? (
                <button
                  onClick={() => setShowDeleteConfirm(true)}
                  className="w-full flex items-center justify-center space-x-2 p-2 border-2 text-sm bg-red-500 text-white rounded-lg hover:bg-red-60 hover:border-red-700 transition-colors"
                >
                  <FiTrash2 size={16} />
                  <span>Supprimer mon compte</span>
                </button>
              ) : (
                <div className="space-y-4">
                  <div className="bg-red-50 border border-red-200 rounded-lg p-4">
                    <div className="flex items-start space-x-3">
                      <FiAlertTriangle className="text-red-600 mt-0.5" size={20} />
                      <div>
                        <h4 className="font-medium text-red-800 mb-2">Attention !</h4>
                        <p className="text-sm text-red-700">
                          Cette action est irréversible. Toutes vos données seront définitivement supprimées.
                          Êtes-vous sûr de vouloir continuer ?
                        </p>
                      </div>
                    </div>
                  </div>
                  
                  <div className="flex space-x-3">
                    <button
                      onClick={handleDeleteAccount}
                      className="flex-1 bg-red-600 hover:bg-red-700 text-white py-2 px-4 rounded-lg transition-colors"
                    >
                      Oui, supprimer
                    </button>
                    <button
                      onClick={() => setShowDeleteConfirm(false)}
                      className="flex-1 bg-gray-200 hover:bg-gray-300 text-gray-800 py-2 px-4 rounded-lg transition-colors"
                    >
                      Annuler
                    </button>
                  </div>
                </div>
              )}
            </div>
          </div>
        </div>

        {/* Contenu principal - Informations générales et sécurité */}
        <div className="lg:col-span-2 space-y-8">
          {/* Informations générales */}
          <div className="bg-white rounded-xl shadow-sm border border-gray-200">
            <div className="p-6 border-b border-gray-200">
              <div className="flex justify-between items-center">
                <h2 className="text-xl font-semibold text-gray-900">Informations générales</h2>
                <button
                  onClick={() => setIsEditing(!isEditing)}
                  className="text-yellow-600 hover:text-yellow-800 flex items-center space-x-2"
                >
                  <FiEdit3 size={14} />
                  <span>{isEditing ? 'Annuler' : 'Modifier'}</span>
                </button>
              </div>
            </div>

            <div className="p-6 space-y-6">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Nom du magasin
                  </label>
                  <div className="relative">
                    <FiUser className="absolute left-3 top-2 text-gray-400" size={20} />
                    <input
                      type="text"
                      name="store_name"
                      value={formData.store_name}
                      onChange={handleInputChange}
                      disabled={!isEditing}
                      className={`w-full pl-10 pr-4 py-2 text-sm font-bold border rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent ${
                        isEditing ? 'border-gray-300 bg-white' : 'border-gray-200 bg-gray-50'
                      }`}
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Email
                  </label>
                  <div className="relative">
                    <FiMail className="absolute left-3 top-2 text-gray-400" size={20} />
                    <input
                      type="email"
                      name="email"
                      value={formData.email}
                      onChange={handleInputChange}
                      disabled
                      className={`w-full pl-10 pr-4 py-2 text-sm font-bold border rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent ${
                        isEditing ? 'border-gray-300 bg-white' : 'border-gray-200 bg-gray-50'
                      }`}
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Téléphone
                  </label>
                  <div className="relative">
                    <FiPhone className="absolute left-3 top-2 text-gray-400" size={20} />
                    <input
                      type="tel"
                      name="phone"
                      value={formData.phone}
                      onChange={handleInputChange}
                      disabled={!isEditing}
                      className={`w-full pl-10 pr-4 py-2 text-sm font-bold border rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent ${
                        isEditing ? 'border-gray-300 bg-white' : 'border-gray-200 bg-gray-50'
                      }`}
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Adresse
                  </label>
                  <div className="relative">
                    <FiMapPin className="absolute left-3 top-2 text-gray-400" size={20} />
                    <input
                      type="text"
                      name="address"
                      value={formData.address}
                      onChange={handleInputChange}
                      disabled={!isEditing}
                      className={`w-full pl-10 pr-4 py-2 text-sm font-bold border rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent ${
                        isEditing ? 'border-gray-300 bg-white' : 'border-gray-200 bg-gray-50'
                      }`}
                    />
                  </div>
                </div>
                  <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Responsable
                  </label>
                  <div className="relative">
                    <FiMapPin className="absolute left-3 top-2 text-gray-400" size={20} />
                    <input
                      type="text"
                      name="name"
                      value={formData.name}
                      onChange={handleInputChange}
                      disabled={!isEditing}
                      className={`w-full pl-10 pr-4 py-2 text-sm font-bold border rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent ${
                        isEditing ? 'border-gray-300 bg-white' : 'border-gray-200 bg-gray-50'
                      }`}
                    />
                  </div>
                </div>
                 <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Description
                </label>
                <textarea
                  name="description"
                  value={formData.description}
                  onChange={handleInputChange}
                  disabled={!isEditing}
                  rows={4}
                  className={`w-full px-4 py-2 text-sm font-bold border rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent resize-none ${
                    isEditing ? 'border-gray-300 bg-white' : 'border-gray-200 bg-gray-50'
                  }`}
                  placeholder="Décrivez votre magasin..."
                />
              </div>
              </div>
              {isEditing && (
                <div className="flex justify-end space-x-4">
                  <button
                    onClick={() => setIsEditing(false)}
                    className="px-6 py-1 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50"
                  >
                    Annuler
                  </button>
                  <button
                    onClick={handleSaveProfile}
                    className="px-6 py-1 bg-yellow-600 text-white rounded-lg hover:bg-blue-700 flex items-center space-x-2"
                  >
                    <FiSave size={16} />
                    <span>Sauvegarder</span>
                  </button>
                </div>
              )}
            </div>
          </div>

          {/* Sécurité - Changement de mot de passe */}
          <div className="bg-white rounded-xl shadow-sm border border-gray-200">
            <div className="p-6 border-b border-gray-200">
              <div className="flex justify-between items-center">
                <div>
                  <h2 className="text-xl font-semibold text-gray-900">Sécurité</h2>
                  <p className="text-gray-600 text-sm mt-1">Gérez votre mot de passe et sécurité</p>
                </div>
                <button
                  onClick={() => setShowPasswordForm(!showPasswordForm)}
                  className="bg-yellow-600 hover:bg-yellow-700 text-white px-4 py-1 rounded-lg flex items-center space-x-2"
                >
                  <FiLock size={16} />
                  <span>Changer le mot de passe</span>
                </button>
              </div>
            </div>

            {showPasswordForm && (
              <div className="p-6 bg-gray-50">
                <div className="space-y-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      Mot de passe actuel
                    </label>
                    <div className="relative">
                      <FiLock className="absolute left-3 top-2 text-gray-400" size={20} />
                      <input
                        type={showCurrentPassword ? 'text' : 'password'}
                        name="currentPassword"
                        value={passwordData.currentPassword}
                        onChange={handlePasswordChange}
                        className="w-full pl-10 pr-12 py-2 text-sm border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                      />
                      <button
                        type="button"
                        onClick={() => setShowCurrentPassword(!showCurrentPassword)}
                        className="absolute right-3 top-3 text-gray-400 hover:text-gray-600"
                      >
                        {showCurrentPassword ? <FiEyeOff size={20} /> : <FiEye size={20} />}
                      </button>
                    </div>
                  </div>

                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      Nouveau mot de passe
                    </label>
                    <div className="relative">
                      <FiLock className="absolute left-3 top-2 text-gray-400" size={20} />
                      <input
                        type={showNewPassword ? 'text' : 'password'}
                        name="newPassword"
                        value={passwordData.newPassword}
                        onChange={handlePasswordChange}
                        className="w-full pl-10 pr-12 py-2 text-sm border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                      />
                      <button
                        type="button"
                        onClick={() => setShowNewPassword(!showNewPassword)}
                        className="absolute right-3 top-2 text-gray-400 hover:text-gray-600"
                      >
                        {showNewPassword ? <FiEyeOff size={20} /> : <FiEye size={20} />}
                      </button>
                    </div>
                  </div>

                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      Confirmer le nouveau mot de passe
                    </label>
                    <div className="relative">
                      <FiLock className="absolute left-3 top-2 text-gray-400" size={20} />
                      <input
                        type={showConfirmPassword ? 'text' : 'password'}
                        name="confirmPassword"
                        value={passwordData.confirmPassword}
                        onChange={handlePasswordChange}
                        className="w-full pl-10 pr-12 py-2 text-sm border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                      />
                      <button
                        type="button"
                        onClick={() => setShowConfirmPassword(!showConfirmPassword)}
                        className="absolute right-3 top-3 text-gray-400 hover:text-gray-600"
                      >
                        {showConfirmPassword ? <FiEyeOff size={20} /> : <FiEye size={20} />}
                      </button>
                    </div>
                  </div>

                  <div className="flex justify-end space-x-4 pt-4">
                    <button
                      onClick={() => setShowPasswordForm(false)}
                      className="px-6 py-1 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50"
                    >
                      Annuler
                    </button>
                    <button
                      onClick={handlePasswordSubmit}
                      className="px-6 py-1 bg-yellow-600 text-white rounded-lg hover:bg-green-700"
                    >
                      Changer le mot de passe
                    </button>
                  </div>
                </div>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default ProfilePage;