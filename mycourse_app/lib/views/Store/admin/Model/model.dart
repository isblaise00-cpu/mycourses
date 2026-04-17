// Modèle pour le Supermarché
class Supermarche {
  final String id;
  final String nom;
  final String adresse;
  final String telephone;
  final String email;
  final String? logo;
  final bool actif;

  Supermarche({
    required this.id,
    required this.nom,
    required this.adresse,
    required this.telephone,
    required this.email,
    this.logo,
    required this.actif,
  });
}

// Modèle pour les Rayons
class Rayon {
  final String id;
  final String nom;
  final String description;
  final String icone;
  final bool actif;
  final int nombreCategories;

  Rayon({
    required this.id,
    required this.nom,
    required this.description,
    required this.icone,
    required this.actif,
    required this.nombreCategories,
  });
}

// Modèle pour les Catégories
class Categorie {
  final String id;
  final String nom;
  final String rayonId;
  final String rayonNom;
  final String description;
  final String icone;
  final int nombreProduits;

  Categorie({
    required this.id,
    required this.nom,
    required this.rayonId,
    required this.rayonNom,
    required this.description,
    required this.icone,
    required this.nombreProduits,
  });
}

// Modèle pour les Produits
class Produit {
  final String id;
  final String nom;
  final String categorieId;
  final String categorieNom;
  final double prix;
  final int stock;
  final String description;
  final String? image;
  final String codeBarres;
  final bool disponible;

  Produit({
    required this.id,
    required this.nom,
    required this.categorieId,
    required this.categorieNom,
    required this.prix,
    required this.stock,
    required this.description,
    this.image,
    required this.codeBarres,
    required this.disponible,
  });
}

// Modèle pour les Commandes
class Commande {
  final String id;
  final String clientNom;
  final String clientTelephone;
  final String clientAdresse;
  final double montantTotal;
  final String statut;
  final DateTime dateCommande;
  final List<ProduitCommande> produits;
  final String? notes;

  Commande({
    required this.id,
    required this.clientNom,
    required this.clientTelephone,
    required this.clientAdresse,
    required this.montantTotal,
    required this.statut,
    required this.dateCommande,
    required this.produits,
    this.notes,
  });
}

// Modèle pour les Produits dans une Commande
class ProduitCommande {
  final String produitId;
  final String produitNom;
  final double prix;
  final int quantite;
  final double sousTotal;

  ProduitCommande({
    required this.produitId,
    required this.produitNom,
    required this.prix,
    required this.quantite,
    required this.sousTotal,
  });
}

// Modèle pour les Statistiques
class Statistiques {
  final int totalCommandes;
  final int commandesEnCours;
  final int commandesTraitees;
  final int produitsRupture;
  final double chiffreAffaires;
  final int totalRayons;
  final int totalCategories;
  final int totalProduits;

  Statistiques({
    required this.totalCommandes,
    required this.commandesEnCours,
    required this.commandesTraitees,
    required this.produitsRupture,
    required this.chiffreAffaires,
    required this.totalRayons,
    required this.totalCategories,
    required this.totalProduits,
  });
}

// Données de test pour les Rayons
final List<Rayon> rayonsData = [
  Rayon(
    id: '1',
    nom: 'Alimentation',
    description: 'Produits alimentaires de base',
    icone: '',
    actif: true,
    nombreCategories: 8,
  ),
  Rayon(
    id: '2',
    nom: 'Boissons',
    description: 'Boissons et rafraîchissements',
    icone: '',
    actif: true,
    nombreCategories: 5,
  ),
  Rayon(
    id: '3',
    nom: 'Hygiène',
    description: 'Produits d\'hygiène et beauté',
    icone: '',
    actif: true,
    nombreCategories: 6,
  ),
  Rayon(
    id: '4',
    nom: 'Entretien',
    description: 'Produits d\'entretien ménager',
    icone: '',
    actif: true,
    nombreCategories: 4,
  ),
];

// Données de test pour les Catégories
final List<Categorie> categoriesData = [
  Categorie(
    id: '1',
    nom: 'Fruits et Légumes',
    rayonId: '1',
    rayonNom: 'Alimentation',
    description: 'Fruits et légumes frais',
    icone: '',
    nombreProduits: 25,
  ),
  Categorie(
    id: '2',
    nom: 'Viandes',
    rayonId: '1',
    rayonNom: 'Alimentation',
    description: 'Viandes et volailles',
    icone: '',
    nombreProduits: 15,
  ),
  Categorie(
    id: '3',
    nom: 'Eaux',
    rayonId: '2',
    rayonNom: 'Boissons',
    description: 'Eaux minérales et de source',
    icone: '',
    nombreProduits: 12,
  ),
  Categorie(
    id: '4',
    nom: 'Sodas',
    rayonId: '2',
    rayonNom: 'Boissons',
    description: 'Sodas et boissons gazeuses',
    icone: '',
    nombreProduits: 18,
  ),
];

// Données de test pour les Produits
final List<Produit> produitsData = [
  Produit(
    id: '1',
    nom: 'Pommes Golden',
    categorieId: '1',
    categorieNom: 'Fruits et Légumes',
    prix: 2.50,
    stock: 45,
    description: 'Pommes Golden fraîches et juteuses',
    codeBarres: '123456789',
    disponible: true,
  ),
  Produit(
    id: '2',
    nom: 'Poulet Fermier',
    categorieId: '2',
    categorieNom: 'Viandes',
    prix: 8.90,
    stock: 12,
    description: 'Poulet fermier de qualité',
    codeBarres: '987654321',
    disponible: true,
  ),
  Produit(
    id: '3',
    nom: 'Eau Minérale 1.5L',
    categorieId: '3',
    categorieNom: 'Eaux',
    prix: 0.80,
    stock: 0,
    description: 'Eau minérale naturelle',
    codeBarres: '456789123',
    disponible: false,
  ),
];

// Données de test pour les Commandes
final List<Commande> commandesData = [
  Commande(
    id: 'CMD001',
    clientNom: 'Marie Dupont',
    clientTelephone: '+33 6 12 34 56 78',
    clientAdresse: '123 Rue de la Paix, Paris',
    montantTotal: 45.80,
    statut: 'En cours',
    dateCommande: DateTime.now().subtract(const Duration(hours: 2)),
    produits: [
      ProduitCommande(
        produitId: '1',
        produitNom: 'Pommes Golden',
        prix: 2.50,
        quantite: 2,
        sousTotal: 5.00,
      ),
      ProduitCommande(
        produitId: '2',
        produitNom: 'Poulet Fermier',
        prix: 8.90,
        quantite: 1,
        sousTotal: 8.90,
      ),
    ],
    notes: 'Livraison avant 18h',
  ),
  Commande(
    id: 'CMD002',
    clientNom: 'Jean Martin',
    clientTelephone: '+33 6 98 76 54 32',
    clientAdresse: '456 Avenue des Champs, Lyon',
    montantTotal: 32.50,
    statut: 'Traité',
    dateCommande: DateTime.now().subtract(const Duration(days: 1)),
    produits: [
      ProduitCommande(
        produitId: '3',
        produitNom: 'Eau Minérale 1.5L',
        prix: 0.80,
        quantite: 5,
        sousTotal: 4.00,
      ),
    ],
  ),
  Commande(
    id: 'CMD003',
    clientNom: 'Sophie Bernard',
    clientTelephone: '+33 6 11 22 33 44',
    clientAdresse: '789 Boulevard Central, Marseille',
    montantTotal: 67.20,
    statut: 'En cours',
    dateCommande: DateTime.now().subtract(const Duration(hours: 1)),
    produits: [
      ProduitCommande(
        produitId: '1',
        produitNom: 'Pommes Golden',
        prix: 2.50,
        quantite: 3,
        sousTotal: 7.50,
      ),
      ProduitCommande(
        produitId: '2',
        produitNom: 'Poulet Fermier',
        prix: 8.90,
        quantite: 2,
        sousTotal: 17.80,
      ),
    ],
  ),
];

// Statistiques de test
final Statistiques statistiquesData = Statistiques(
  totalCommandes: 156,
  commandesEnCours: 23,
  commandesTraitees: 133,
  produitsRupture: 8,
  chiffreAffaires: 12450.75,
  totalRayons: 4,
  totalCategories: 23,
  totalProduits: 342,
);

// Données pour les icônes du menu (utilise les icônes Material Design)
const menuIcons = [
  'dashboard',
  'shopping_cart',
  'category',
  'inventory',
  'analytics',
  'settings',
];

// Anciens modèles conservés pour compatibilité
class RecentActivity {
  final String icon;
  final String label;
  final String amount;
  final String status;

  RecentActivity({
    required this.icon,
    required this.label,
    required this.amount,
    required this.status,
  });
}

List<RecentActivity> recentActivities = [
  RecentActivity(
      icon: 'water_drop',
      label: 'Water Bill',
      amount: "\$120",
      status: "Successefully"),
  RecentActivity(
    icon: 'account_balance_wallet',
    label: 'Income Salary',
    amount: "\$4500",
    status: "Received",
  ),
  RecentActivity(
      icon: 'electric_bolt',
      label: 'Electric Bill',
      amount: "\$150",
      status: "Successefully"),
  RecentActivity(
      icon: 'wifi',
      label: 'Internet Bill',
      amount: "\$60",
      status: "Successefully"),
];

class UpcomingPayment {
  final String icon;
  final String label;
  final String amount;
  final String status;

  UpcomingPayment({
    required this.icon,
    required this.label,
    required this.amount,
    required this.status,
  });
}

List<UpcomingPayment> upcomingPayments = [
  UpcomingPayment(
      icon: 'home', label: 'Home Rent', amount: "\$1500", status: "Pending"),
  UpcomingPayment(
      icon: 'car_insurance',
      label: 'Car Insurance',
      amount: "\$150",
      status: "Pending"),
];

class TransactionHistory {
  final String avatar;
  final String label;
  final String amount;
  final String time;
  final String status;

  TransactionHistory({
    required this.avatar,
    required this.label,
    required this.amount,
    required this.time,
    required this.status,
  });
}

List<TransactionHistory> transactionHistory = [
  TransactionHistory(
    avatar:
        'https://www.shutterstock.com/image-photo/head-shot-portrait-close-smiling-600nw-1714666150.jpg',
    label: 'Car Insurance',
    amount: "\$350",
    time: "10:42:23 AM",
    status: "Completed",
  ),
  TransactionHistory(
    avatar:
        'https://portraitsrefined.com/wp-content/uploads/2021/10/headshot-girl-smiling.jpg',
    label: 'Loan',
    amount: "\$1200",
    time: "12:42:00 PM",
    status: "Completed",
  ),
  TransactionHistory(
    avatar:
        'https://media.istockphoto.com/id/1437816897/photo/business-woman-manager-or-human-resources-portrait-for-career-success-company-we-are-hiring.jpg?s=612x612&w=0&k=20&c=tyLvtzutRh22j9GqSGI33Z4HpIwv9vL_MZw_xOE19NQ=',
    label: 'Online Payment',
    amount: "\$154",
    time: "10:42:23 PM",
    status: "Completed",
  ),
];

class InfoCardModel {
  final String icon;
  final String label;
  final String amount;

  InfoCardModel({
    required this.icon,
    required this.label,
    required this.amount,
  });
}

final List<InfoCardModel> infoCardData = [
  InfoCardModel(
    icon: 'credit_card',
    label: 'Transfer via \nCard number',
    amount: '\$1200',
  ),
  InfoCardModel(
    icon: 'account_balance',
    label: 'Transfer via \nOnline Banks',
    amount: '\$150',
  ),
  InfoCardModel(
    icon: 'account_balance_wallet',
    label: 'Transfer \nSame Bank',
    amount: '\$1500',
  ),
  InfoCardModel(
    icon: 'description',
    label: 'Transfer to \nOther Bank',
    amount: '\$1500',
  ),
];
