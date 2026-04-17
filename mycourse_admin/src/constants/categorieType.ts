export interface CategorieType {
  id: number;
  name: string;
  rayon_id: number;
  rayon_name?: string;
  secteur_name?: string;
  created_at?: string;
  updated_at?: string;
}

export interface CategorieLoader {
  categories: CategorieType[];
  hierarchie: HierarchieItem[];
  secteurs: SecteurHierarchie[];
  rayons: RayonHierarchie[];
}

export interface CategorieResponse {
  message: string;
  categorie?: CategorieType;
  categories?: CategorieType[];
}

export interface CategorieFormData {
  name: string;
  rayonId: number;
}

// Types pour la hiérarchie
export interface HierarchieItem {
  id: number;
  name: string;
  rayons: {
    id: number;
    name: string;
  }[];
}

export interface SecteurHierarchie {
  id: number;
  name: string;
}

export interface RayonHierarchie {
  id: number;
  name: string;
  secteur_id: number;
  secteur_name: string;
}

