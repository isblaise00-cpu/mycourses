import { GoBell } from 'react-icons/go'
import { shopInfoType } from '../../constants/ShopInfo'
import { FiLock, FiMap, FiPhone } from 'react-icons/fi';
import { useEffect, useRef, useState } from 'react';
import { IoClose } from 'react-icons/io5';


const Header = ( shopInfo: shopInfoType ) => {
 const [showNotifications, setShowNotifications] = useState(false);
  const [showProfile, setShowProfile] = useState(false);
  const profileRef = useRef<HTMLDivElement>(null);
  const notificationRef = useRef<HTMLDivElement>(null);

  // Fermer les menus quand on clique à l'extérieur
  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (profileRef.current && !profileRef.current.contains(event.target as Node)) {
        setShowProfile(false);
      }
      if (notificationRef.current && !notificationRef.current.contains(event.target as Node)) {
        setShowNotifications(false);
      }
    };

    document.addEventListener('mousedown', handleClickOutside);
    return () => {
      document.removeEventListener('mousedown', handleClickOutside);
    };
  }, []);

  const handleNotificationClick = () => {
    setShowNotifications(!showNotifications);
    setShowProfile(false); // Fermer le profil si ouvert
  };

  const handleProfileHover = () => {
    setShowProfile(true);
    setShowNotifications(false); // Fermer les notifications si ouvertes
  };

  const handlePasswordChange = () => {
    // Logique pour changer le mot de passe
    console.log('Redirection vers changement de mot de passe');
  };

  return (
    <>
      <div className="flex justify-between items-center p-4 relative">
        <div>
          <p className='text-xl font-semibold'>{shopInfo?.store_name},</p>
          <h1 className='text-xs'>Heureux de vous revoir dans votre espace !</h1>
        </div>
        
        <div className="flex items-center space-x-5">
          <div className='flex items-center space-x-5'>
            {/* Bouton de notification */}
            <button 
              onClick={handleNotificationClick}
              className='relative text-2xl text-gray-500 hover:text-gray-700 transition-colors'
            >
              <GoBell size={25}/>
              <span className='absolute top-0 right-0 -mt-1 -mr-1 flex justify-center items-center bg-yellow-600 text-white font-semibold text-[10px] w-5 h-4 rounded-full border-2 border-white'>
                0
              </span>
            </button>
            
            {/* Image de profil */}
            <div 
              ref={profileRef}
              className="relative"
              onMouseEnter={handleProfileHover}
              onMouseLeave={() => setShowProfile(false)}
            >
              <img 
                className="w-8 h-8 rounded-full border-4 border-yellow-600 cursor-pointer hover:border-yellow-700 transition-colors" 
               src={shopInfo?.logo}
                alt="Profile" 
              />
              
              {/* Menu déroulant du profil */}
              {showProfile && (
                <div className="absolute right-0 top-full mt-2 w-64 bg-white rounded-lg shadow-lg border border-gray-200 z-50">
                  <div className="p-4 border-b border-gray-100">
                    <div className="flex items-center space-x-3">
                      <img 
                        className="w-12 h-12 rounded-full border-2 border-yellow-600" 
                        src={shopInfo?.logo}
                        alt="Profile" 
                      />
                      <div>
                        <p className="font-semibold text-gray-800">{shopInfo?.store_name}</p>
                        {shopInfo?.email && (
                          <p className="text-sm text-gray-600">{shopInfo.email}</p>
                        )}
                      </div>
                    </div>
                  </div>
                  
                  <div className="p-2">
                    {shopInfo?.phone && (
                      <div className="flex items-center space-x-2 px-3 py-2 text-sm text-gray-600">
                        <FiPhone size={16} />
                        <span>{shopInfo.phone}</span>
                      </div>
                    )}
                    {shopInfo?.adresse && (
                      <div className="flex items-center space-x-2 px-3 py-2 text-sm text-gray-600">
                        <FiMap size={16} />
                        <span>{shopInfo.adresse}</span>
                      </div>
                    )}
                    
                    <hr className="my-2" />
                    
                    <button
                      onClick={handlePasswordChange}
                      className="w-full flex items-center space-x-2 px-3 py-2 text-sm text-gray-700 hover:bg-gray-50 rounded transition-colors"
                    >
                      <FiLock size={16} />
                      <span>Changer le mot de passe</span>
                    </button>
                  </div>
                </div>
              )}
            </div>
          </div>
        </div>
      </div>

      {/* Overlay pour les notifications */}
      {showNotifications && (
        <div className="fixed inset-0 bg-black bg-opacity-50 z-40" onClick={() => setShowNotifications(false)}>
          {/* Barre latérale des notifications */}
          <div 
            ref={notificationRef}
            className="fixed right-0 top-0 h-full w-80 bg-white shadow-lg transform transition-transform duration-300 ease-in-out z-50"
            onClick={(e) => e.stopPropagation()}
          >
            {/* Header de la barre de notification */}
            <div className="flex justify-between items-center p-4 border-b border-gray-200">
              <h2 className="text-lg font-semibold text-gray-800">Notifications</h2>
              <button
                onClick={() => setShowNotifications(false)}
                className="text-gray-500 hover:text-gray-700 transition-colors"
              >
                <IoClose size={24} />
              </button>
            </div>
            
            {/* Contenu des notifications */}
            <div className="p-4">
              <div className="flex flex-col items-center justify-center h-64 text-center">
                <div className="mb-4">
                  <GoBell size={48} className="text-gray-300" />
                </div>
                <p className="text-gray-500 text-lg font-medium mb-2">Aucune nouvelle notification</p>
                <p className="text-gray-400 text-sm">
                  Vous êtes à jour ! Toutes vos notifications ont été lues.
                </p>
              </div>
            </div>
          </div>
        </div>
      )}
    </>
  );
};

export default Header;