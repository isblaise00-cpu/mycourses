export interface ImageInfoType {
    id: number;
    name: string;
    contentType: string;
    data: string;

};

export interface LoaderDataImage {
    images: ImageInfoType[];
    message: string | null;
    magasinId: number;
}