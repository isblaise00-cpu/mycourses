interface ModalCategorieProps {
isOpen: boolean;
onClose: () => void; 
children: React.ReactNode; 
}

const ModalCategorie : React.FC<ModalCategorieProps> = ({ isOpen, onClose, children }) => {
    if (!isOpen) return null;

    return (
      <div className="modal-overlay">
        <div className="modal-content">
          <button className="modal-close" onClick={onClose}>
            &times;
          </button>
          {children}
        </div>
      </div>
    );
  };

export default ModalCategorie