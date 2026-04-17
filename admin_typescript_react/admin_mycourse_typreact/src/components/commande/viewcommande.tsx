
import { QRCodeSVG } from "qrcode.react";
import { OrderType } from "../../constants/orderInfoType";


interface OrderProps {
    order: OrderType;
}

const ViewCommande: React.FC<OrderProps> = ({ order }) => {

    const formatDate = (dateString: string) => {
        const date = new Date(dateString);
        return new Intl.DateTimeFormat('fr-FR', {
            day: '2-digit',
            month: '2-digit',
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit'
        }).format(date);
    };

    // Formatter le prix
    const formatPrice = (price: string) => {
        return Number(price).toLocaleString('fr-FR', {
            style: 'currency',
            currency: 'XOF'
        });
    };

    // Générer le contenu du QR code
    const generateQRContent = () => {
        return JSON.stringify({
            ref: order.ref,
            codeRetrait: order.code_retrait,
            client: order.user.name,
            phone: order.user.phone,
            total: order.total
        });
    };

    return (
        <div className="space-y-6 p-4">
            {/* En-tête de la commande */}
            <div className="space-y-2">
                <div className="flex justify-between items-center">
                    <div className="flex gap-2 items-center">
                        <h5 className="font-medium text-sm">Référence:</h5>
                        <h5 className="font-bold text-sm text-amber-600">{order.ref}</h5>
                    </div>

                    <span className="px-3 py-1 rounded-full text-xs font-medium capitalize"
                        style={{
                            backgroundColor: order.status === 'Commande Récupérer' ? '#DEF7EC' : '#FEF3C7',
                            color: order.status === 'Commande Récupérer' ? '#03543F' : '#92400E'
                        }}>
                        {order.status}
                    </span>
                </div>
                <p className="text-gray-600 text-xs font-bold">
                    Date: {formatDate(order.created_at)}
                </p>
            </div>

            {/* QR Code */}
            <div className="flex justify-center">
                <div className="flex flex-col items-center p-3 bg-white rounded-lg border border-gray-200 shadow-sm">
                    <QRCodeSVG
                        id="order-qrcode"
                        value={generateQRContent()}
                        size={150}
                        level={"H"}
                        includeMargin={true}
                    />
                    <p className="mt-2 text-xs text-center text-gray-500">Code QR de la commande</p>
                </div>
            </div>

            {/* Informations client */}
            <div className="space-y-2">
                <h6 className="font-bold">Informations client</h6>
                <hr />
                <div className="bg-gray-100 p-3 rounded-lg space-y-1">
                    <div className="flex gap-2 items-center mb-2">
                        <p className="text-sm">Nom:  </p>
                        <p className="text-sm font-bold">{order.user.name}</p>
                    </div>
                    <div className="flex gap-2 items-center mb-2">
                        <p className="text-sm">Téléphone: </p>
                        <p className="text-sm font-bold">{order.user.phone}</p>
                    </div>
                    <div className="flex gap-2 items-center mb-2">
                        <p className="text-sm">Adresse de livraison: </p>
                        <p className="text-sm font-bold">{order.delivery_adresse}</p>
                    </div>
                </div>
            </div>

            {/* Code de retrait */}
            {order.code_retrait && (
                <div className="space-y-2">
                    <h6 className="font-bold">Code de retrait</h6>
                    <div className="bg-amber-50 p-3 rounded-lg">
                        <p className="text-amber-600 font-bold text-center text-lg">
                            {order.code_retrait}
                        </p>
                    </div>
                </div>
            )}

            {/* Liste des produits */}
            <div className="space-y-2">
                <h6 className="font-bold">Produits commandés</h6>
                <div className="divide-y divide-gray-200 space-y-4">
                    {order.products.map((product) => (
                        <div
                            key={product.productId}
                            className="py-4 px-4 flex items-center gap-4 bg-white shadow-md rounded-lg hover:shadow-lg transition-shadow duration-300"
                        >
                            {/* Image du produit */}
                            <img
                                className="w-16 h-16 object-contain rounded-md border border-gray-200"
                                src={`data:image/png;base64,${product.photo.url}`}
                                alt={product.name}
                            />

                            {/* Détails du produit */}
                            <div className="flex-1">
                                <h3 className="text-sm font-bold text-gray-800 truncate">
                                    {product.name}
                                </h3>
                                <p className="text-xs text-gray-600">Quantité : {product.quantity}</p>
                            </div>

                            {/* Prix */}
                            <p className="text-sm font-bold text-gray-900 whitespace-nowrap">
                                {formatPrice(product.price)}
                            </p>
                        </div>
                    ))}
                </div>
            </div>
            <div className="py-4 border-t border-gray-200">
                <div className="flex justify-between items-center">
                    <h6 className="font-medium">Total</h6>
                    <p className="text-lg text-amber-600 font-bold">  {formatPrice(
                        order.products.reduce((total, product) =>
                            total + (product.quantity * Number(product.price)), 0
                        ).toString()
                    )}</p>
                </div>
            </div>
        </div>
    );
};

export default ViewCommande;