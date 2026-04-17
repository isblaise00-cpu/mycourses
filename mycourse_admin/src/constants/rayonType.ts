export interface RayonType {
  id: number;
  secteur_id: number;
  name: string;
  secteur_name?: string;
  created_at?: string;
  updated_at?: string;
}

export interface RayonLoader {
  rayons: RayonType[];
}

export interface RayonResponse {
  message: string;
  rayon?: RayonType;
  rayons?: RayonType[];
}

export interface RayonFormData {
  name: string;
  secteurId: number;
}
