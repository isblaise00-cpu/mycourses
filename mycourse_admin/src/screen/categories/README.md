# Module Catégories - CRUD Complet avec Hiérarchie

## Description

Ce module permet la gestion complète des catégories dans l'application MyCourses Admin. Les catégories suivent une hiérarchie à trois niveaux : **Secteurs > Rayons > Catégories**.

## Hiérarchie des données

```
Secteurs (Activités)
├── Rayons
    └── Catégories
```

## Fonctionnalités

### ✅ Affichage des catégories

- Liste paginée avec hiérarchie complète (Secteur > Rayon > Catégorie)
- Filtrage avancé par secteur, rayon et recherche textuelle
- Badges colorés pour distinguer secteurs (bleu) et rayons (vert)
- Interface responsive et moderne

### ✅ Ajout de catégories

- Sélection hiérarchique : Secteur puis Rayon
- Validation des dépendances hiérarchiques
- Aperçu en temps réel de la catégorie à créer
- Vérification des doublons par rayon

### ✅ Modification de catégories

- Modification du nom et/ou changement de rayon
- Pré-sélection du secteur et rayon actuels
- Validation des contraintes hiérarchiques
- Gestion des conflits de noms

### ✅ Suppression de catégories

- Modal de confirmation avec informations hiérarchiques
- Affichage du rayon et secteur associés
- Suppression sécurisée avec authentification

### ✅ Importation en lot

- Support des fichiers CSV et Excel (.csv, .xlsx, .xls)
- Format : colonnes `nom` et `rayon` obligatoires
- Validation automatique de l'existence des rayons
- Gestion intelligente des doublons

### ✅ Export de template

- Template Excel pré-formaté avec exemples
- Instructions intégrées et format détaillé
- Colonnes obligatoires clairement indiquées

## Structure des fichiers

```
src/screen/categories/
├── Categories.tsx             # Composant principal de la page
├── README.md                  # Documentation (ce fichier)

src/components/categorie/
├── CategorieTable.tsx         # Table avec filtres hiérarchiques
├── CategorieModal.tsx         # Modal avec sélection hiérarchique
├── DeleteCategorieModal.tsx   # Modal de confirmation de suppression
├── ImportCategorieModal.tsx   # Modal d'importation de fichiers

src/constants/
├── categorieType.ts           # Types TypeScript pour les catégories

src/hooks/
├── categories_loader.ts       # Hook de chargement complet
```

## API Endpoints utilisés

- `GET /categories/getCategories` - Récupération de toutes les catégories
- `GET /categories/hierarchy` - Récupération de la hiérarchie complète
- `POST /categories/add` - Ajout d'une nouvelle catégorie
- `PUT /categories/edit/:id` - Modification d'une catégorie
- `DELETE /categories/delete/:id` - Suppression d'une catégorie
- `GET /categories/template` - Téléchargement du template Excel
- `POST /categories/upload` - Import de catégories via fichier
- `GET /categories/rayon/:rayonId` - Catégories par rayon
- `GET /categories/secteur/:secteurId` - Catégories par secteur

## Gestion de la hiérarchie

### Dépendances

- **Secteurs** : Gérés dans le module "Activités"
- **Rayons** : Gérés dans le module "Rayons"
- **Catégories** : Ce module (dépend des deux précédents)

### Sélection hiérarchique

1. **Sélection du secteur** → Charge les rayons disponibles
2. **Sélection du rayon** → Permet la création de la catégorie
3. **Validation** → Vérification de l'existence du rayon

### Filtrage intelligent

- **Par secteur** : Filtre les rayons et catégories associées
- **Par rayon** : Dépend du secteur sélectionné
- **Par recherche** : Recherche dans nom, rayon et secteur
- **Réinitialisation** : Bouton pour effacer tous les filtres

## Format d'importation

### Structure du fichier CSV/Excel :

```csv
nom,rayon
Chemises,Mode
Pantalons,Mode
Ordinateurs,Électronique
Téléphones,Électronique
Fruits,Alimentation
Légumes,Alimentation
```

### Règles d'importation :

- Colonnes `nom` et `rayon` obligatoires
- Une catégorie par ligne
- Les rayons doivent exister en base de données
- Les doublons (même nom + même rayon) sont ignorés
- Les espaces en début/fin sont supprimés automatiquement

## Fonctionnalités avancées

### 🔍 **Filtrage multi-niveaux**

- Filtrage par secteur avec mise à jour automatique des rayons
- Recherche textuelle dans tous les champs
- Compteurs et statistiques en temps réel
- Reset intelligent des filtres dépendants

### 🎨 **Interface hiérarchique**

- Badges colorés pour identifier rapidement les niveaux
- Aperçu hiérarchique dans les formulaires
- Navigation intuitive entre les niveaux
- Messages d'aide contextuels

### 🛡️ **Validation robuste**

- Vérification de l'existence des rayons
- Prévention des doublons par rayon
- Validation des dépendances hiérarchiques
- Messages d'erreur contextuels

### 📊 **Gestion des états**

- Chargement progressif de la hiérarchie
- États de chargement visuels
- Gestion des cas d'erreur
- Feedback utilisateur en temps réel

## Messages d'avertissement

### Aucune hiérarchie disponible

Bandeau d'avertissement affiché quand :

- Aucun secteur n'existe
- Aucun rayon n'existe
- Problème de chargement des données

### Actions bloquées

- **Ajout** : Bloqué si aucune hiérarchie
- **Import** : Bloqué si aucun rayon
- **Modification** : Validation des dépendances

## Authentification

Toutes les opérations de modification nécessitent un token JWT valide.

## Navigation

Le module est accessible via le menu "Catégories" dans la sidebar.

## Ordre de création recommandé

1. **Secteurs** (via "Activités")
2. **Rayons** (via "Rayons")
3. **Catégories** (ce module)

Cette hiérarchie assure une organisation logique et cohérente des données produits.

