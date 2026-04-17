# Module Activités - CRUD Secteurs

## Description

Ce module permet la gestion complète des secteurs d'activité dans l'application MyCourses Admin.

## Fonctionnalités

### ✅ Affichage des secteurs

- Liste paginée des secteurs
- Affichage de la photo, nom et date de création
- Interface responsive et moderne

### ✅ Ajout de secteurs

- Formulaire modal pour ajouter un nouveau secteur
- Upload d'image avec aperçu
- Validation des données côté client

### ✅ Modification de secteurs

- Modification des informations existantes
- Pré-remplissage du formulaire avec les données actuelles
- Gestion des images (conservation ou remplacement)

### ✅ Suppression de secteurs

- Modal de confirmation avant suppression
- Suppression sécurisée avec authentification
- Messages de feedback utilisateur

## Structure des fichiers

```
src/screen/activites/
├── Activites.tsx              # Composant principal de la page
├── README.md                  # Documentation (ce fichier)

src/components/secteur/
├── SecteurTable.tsx           # Table d'affichage des secteurs
├── SecteurModal.tsx           # Modal d'ajout/modification
├── DeleteConfirmModal.tsx     # Modal de confirmation de suppression

src/constants/
├── secteurType.ts             # Types TypeScript pour les secteurs

src/hooks/
├── secteur_loader.ts          # Hook de chargement des données
```

## API Endpoints utilisés

- `GET /secteurs` - Récupération de tous les secteurs
- `POST /secteurs/add` - Ajout d'un nouveau secteur
- `PUT /secteurs/update/:id` - Modification d'un secteur
- `DELETE /secteurs/delete/:id` - Suppression d'un secteur

## Authentification

Toutes les opérations (sauf la lecture) nécessitent un token JWT valide stocké dans le localStorage.

## Navigation

Le module est accessible via le menu "Activités" dans la sidebar de l'application.
