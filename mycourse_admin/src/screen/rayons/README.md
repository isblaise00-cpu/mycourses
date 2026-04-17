# Module Rayons - CRUD Complet

## Description

Ce module permet la gestion complète des rayons d'activité dans l'application MyCourses Admin. Les rayons sont liés aux secteurs et permettent une organisation hiérarchique des activités.

## Fonctionnalités

### ✅ Affichage des rayons

- Liste paginée des rayons avec secteur associé
- Recherche par nom de rayon ou secteur
- Affichage du secteur sous forme de badge coloré
- Interface responsive et moderne

### ✅ Ajout de rayons

- Formulaire modal avec sélection du secteur
- Validation des données côté client
- Aperçu en temps réel du rayon à créer
- Vérification des doublons côté serveur

### ✅ Modification de rayons

- Modification du nom et/ou du secteur
- Pré-remplissage du formulaire avec les données actuelles
- Validation des contraintes (pas de doublon dans le même secteur)

### ✅ Suppression de rayons

- Modal de confirmation avec informations détaillées
- Affichage du secteur associé dans la confirmation
- Suppression sécurisée avec authentification

### ✅ Importation en lot

- Support des fichiers CSV et Excel (.csv, .xlsx, .xls)
- Interface de glisser-déposer intuitive
- Validation du format des fichiers
- Gestion des doublons automatique
- Messages de feedback détaillés

### ✅ Export de template

- Téléchargement d'un template Excel pré-formaté
- Instructions intégrées dans le fichier
- Exemples de données pour faciliter l'utilisation

## Structure des fichiers

```
src/screen/rayons/
├── Rayons.tsx                 # Composant principal de la page
├── README.md                  # Documentation (ce fichier)

src/components/rayon/
├── RayonTable.tsx            # Table d'affichage des rayons
├── RayonModal.tsx            # Modal d'ajout/modification
├── DeleteRayonModal.tsx      # Modal de confirmation de suppression
├── ImportRayonModal.tsx      # Modal d'importation de fichiers

src/constants/
├── rayonType.ts              # Types TypeScript pour les rayons

src/hooks/
├── rayon_loader.ts           # Hook de chargement des rayons seuls
├── rayons_combined_loader.ts # Hook de chargement rayons + secteurs
```

## API Endpoints utilisés

- `GET /rayons` - Récupération de tous les rayons
- `POST /rayons/add` - Ajout d'un nouveau rayon
- `PUT /rayons/edit/:id` - Modification d'un rayon
- `DELETE /rayons/delete/:id` - Suppression d'un rayon
- `GET /rayons/template` - Téléchargement du template Excel
- `POST /rayons/upload` - Import de rayons via fichier

## Relations avec les secteurs

Chaque rayon appartient obligatoirement à un secteur :

- Sélection du secteur obligatoire lors de la création
- Possibilité de changer le secteur lors de la modification
- Affichage du nom du secteur dans la liste
- Validation des doublons par secteur

## Format d'importation

### Structure du fichier CSV/Excel :

```
nom
Mode
Électronique
Alimentation
Sport
Livres
```

### Règles d'importation :

- Colonne `nom` obligatoire
- Un rayon par ligne
- Les doublons sont automatiquement ignorés
- Les espaces en début/fin sont supprimés
- Les lignes vides sont ignorées

## Fonctionnalités avancées

### 🔍 **Recherche intelligente**

- Recherche simultanée dans le nom du rayon ET le nom du secteur
- Mise à jour en temps réel
- Reset automatique de la pagination

### 📊 **Statistiques**

- Compteur d'éléments affichés
- Information sur les filtres appliqués
- Pagination intelligente

### 🎨 **Interface utilisateur**

- Design cohérent avec le reste de l'application
- Badges colorés pour les secteurs
- Icônes intuitives pour chaque action
- États de chargement visuels

## Authentification

Toutes les opérations de modification nécessitent un token JWT valide stocké dans le localStorage.

## Navigation

Le module est accessible via le menu "Rayons" dans la sidebar de l'application.

## Gestion d'erreurs

- Messages d'erreur contextuels
- Validation côté client et serveur
- Gestion des erreurs réseau
- Feedback utilisateur via toast notifications
