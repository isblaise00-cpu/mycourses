interface ModalProductsProps {
    isOpen: boolean;
    onClose: () => void;
    children: React.ReactNode;
}

const ModalCommande: React.FC<ModalProductsProps> = ({ isOpen, onClose, children }) => {
    if (!isOpen) return null;
    return (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
            <div className="bg-white p-5 rounded-md relative w-[90%] max-w-[800px] h-[80%] max-h-[800px] flex flex-col  overflow-y-auto">
                <button
                    className="absolute top-2 right-2 border-none bg-transparent text-2xl cursor-pointer"
                    onClick={onClose}
                >
                    &times;
                </button>
                {children}
            </div>
        </div>

    );
}

export default ModalCommande