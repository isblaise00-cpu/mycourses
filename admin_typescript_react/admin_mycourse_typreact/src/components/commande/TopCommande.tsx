interface TopOrdersProps {
    onSearch: (query: string) => void;
    onDateChange: (date: string) => void;
}


const TopCommande: React.FC<TopOrdersProps> = ({ onSearch, onDateChange }) => {


    const handleSearchChange = (e: React.ChangeEvent<HTMLInputElement>) => {
        onSearch(e.target.value);
    };
    const handleDateChange = (e: React.ChangeEvent<HTMLInputElement>) => {
        onDateChange(e.target.value);
    };

    return (
        <div className="flex justify-between">
            <h1 className="text-2xl font-bold">Commandes</h1>
            <div className='hidden md:flex gap-2'>
                <input type="text" placeholder='Rechercher ici ...' className='bg-white px-4 py-2 text-xs rounded-lg focus:outline-0 focus:ring-2 focus:ring-yellow-600'
                    onChange={handleSearchChange} />
                <input
                    type="date"
                    placeholder="Filter par date"
                    className="bg-white px-4 py-2 text-xs rounded-lg focus:outline-0 focus:ring-2 focus:ring-yellow-600"
                    onChange={handleDateChange}
                />
            </div>
        </div>
    );
}

export default TopCommande