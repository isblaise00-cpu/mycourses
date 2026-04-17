import { GoBell } from 'react-icons/go'

interface HeaderProps {
  name: string;
  solde: number | null;
}
 
const Header = ({ name, solde }: HeaderProps) => {

  const formatSolde = (value: number | string | null) => {
    if (value === null || value === undefined) return 'Chargement...';
    
    // Conversion en nombre si nécessaire
    const numericValue = typeof value === 'string' 
      ? parseFloat(value.replace(/\s/g, '\u202F').replace(',', '.')) 
      : value;
  
    if (isNaN(numericValue)) return 'Format invalide';
  
    return new Intl.NumberFormat('fr-FR', {
      style: 'decimal',
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    }).format(numericValue) + ' F CFA';
  };

  return (
    <div className="flex justify-between items-center p-4">
        <div>
            <p className='text-xl font-semibold'>Admin, {name}</p>
            <h1 className='text-xs'>Heureux de vous revoir dans votre espace !</h1>
        </div>
        <div className="flex items-center space-x-5">
        <div className="hidden md:flex items-center space-x-3  ">
          <p className="text-gray-600 font-medium text-xs">Solde</p>
          <div className='bg-white px-3 py-2 rounded-lg '>
          <p className="font-extrabold text-sm">
          {solde !== null ? `${formatSolde(solde)}` : '00.00'}
          </p>
          </div>
          
        </div>
             <div className='flex items-center space-x-5'>
                <button className='relative text-2xl text-gray-500'>
                    <GoBell size={25}/>
                    <span className='absolute top-0 right-0 -mt-1 -mr-1 flex justify-center items-center bg-yellow-600 text-white font-semibold text-[10px] w-5 h-4 rounded-full border-2 border-white'>9</span>
                </button>
                <img className="w-8 h-8 rounded-full border-4 border-yellow-600" src="/images/logo.png" alt="" />
             </div>
        </div>
    </div>
  )
}

export default Header