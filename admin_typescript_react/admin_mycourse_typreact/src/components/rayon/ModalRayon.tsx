interface ModalRayonProps {
  isOpen: boolean;
  onClose: () => void; 
  children: React.ReactNode; 
}

const ModalRayon : React.FC<ModalRayonProps> =({ isOpen, onClose, children }) => {
    if (!isOpen) return null;
    return (
      <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
        <div className="bg-white p-5 rounded-md relative max-w-md w-full">
          <button className="absolute top-2 right-2 border-none bg-transparent text-2xl cursor-pointer" onClick={onClose}>
            &times;
          </button>
          {children}
        </div>
      </div>
    );
}

export default ModalRayon