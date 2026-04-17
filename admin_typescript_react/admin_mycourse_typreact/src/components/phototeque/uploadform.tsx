import React from 'react';

interface UploadformProps {
  onSubmit: (files: FileList) => void;
  isUploading: boolean;
}

const Uploadform: React.FC<UploadformProps> = ({ onSubmit, isUploading }) => {
  const handleFileChange = (event: React.ChangeEvent<HTMLInputElement>) => {
    if (event.target.files && event.target.files.length > 0) {
      onSubmit(event.target.files);
    }
  };

  return (
    <div className="max-w-md mx-auto p-4">
      <form className="space-y-4">
        <div className="border-2 border-dashed border-gray-300 rounded-lg p-4">
          <input
            type="file"
            multiple
            accept="image/jpeg,image/png,image/gif"
            onChange={handleFileChange}
            className="w-full"
            disabled={isUploading}
          />
        </div>

        {isUploading && (
          <div className="text-center text-blue-600">
            Upload en cours...
          </div>
        )}
      </form>
    </div>
  );
};

export default Uploadform;
