# Guide de débogage - Images Base64 des Secteurs

## Problème résolu

Les images des secteurs sont stockées en base64 sur le serveur mais n'étaient pas correctement affichées côté client.

## Solution implémentée

### 1. Traitement des images dans le loader (`secteur_loader.ts`)

- Fonction `processImageData` qui détecte et formate les images base64
- Ajout automatique du préfixe `data:image/type;base64,` si manquant
- Détection automatique du type MIME basé sur les signatures d'images

### 2. Amélioration du composant `ImageWithFallback`

- Gestion native des images base64 avec préfixe `data:`
- Détection des signatures base64 brutes (sans préfixe)
- Fallback vers les chemins de fichiers classiques

### 3. Fonctions utilitaires (`utils/imageUtils.ts`)

- `processImageData()` - Traite et formate les images base64
- `isValidBase64Image()` - Vérifie la validité d'une image base64
- `getMimeTypeFromBase64()` - Détermine le type MIME d'une image

## Comment déboguer

### 1. Console du navigateur

Le composant `Activites` affiche les secteurs chargés dans la console :

```javascript
console.log("Secteurs chargés:", secteurs);
```

### 2. Indicateurs visuels (mode développement)

En mode développement, le type d'image est affiché sous chaque photo :

- "Base64" - Image encodée en base64
- "URL" - Image hébergée sur un serveur
- "Fichier" - Chemin vers un fichier local

### 3. Vérifications à effectuer

#### a) Format des données reçues du serveur

```javascript
// Dans secteur_loader.ts, vérifier :
console.log("Réponse serveur:", response.data.secteurs);
```

#### b) Format après traitement

```javascript
// Vérifier les secteurs traités :
console.log("Secteurs traités:", processedSecteurs);
```

#### c) URL générée par ImageWithFallback

```javascript
// Dans getImageUrl(), ajouter :
console.log("URL générée:", finalUrl);
```

## Types d'images base64 supportés

### Signatures détectées automatiquement :

- **JPEG** : `/9j/` → `data:image/jpeg;base64,`
- **PNG** : `iVBORw0KGgo` → `data:image/png;base64,`
- **GIF** : `R0lGODlh` → `data:image/gif;base64,`
- **WebP** : `UklGR` → `data:image/webp;base64,`

## Test manuel

Pour tester manuellement, vous pouvez :

1. **Vérifier dans les outils de développement** :

   - Onglet Network → voir les requêtes vers `/api/secteurs`
   - Onglet Console → voir les logs de débogage

2. **Tester avec une image base64 simple** :
   ```javascript
   // Image 1x1 pixel rouge en base64
   const testImage =
     "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg==";
   ```

## Résolution des problèmes courants

### Images ne s'affichent pas

1. Vérifier que le serveur retourne bien les données base64
2. Vérifier que `SECTORS_URL` est correctement configuré
3. Vérifier les logs de la console pour les erreurs

### Images coupées ou déformées

1. Vérifier les classes CSS appliquées
2. S'assurer que `object-cover` est utilisé pour maintenir les proportions

### Performances lentes

1. Les images base64 sont plus lourdes que les URLs
2. Considérer la compression côté serveur
3. Implémenter un cache si nécessaire
