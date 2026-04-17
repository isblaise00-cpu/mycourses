import React from "react";
import {
  FaStore,
  FaMotorcycle,
  FaMoneyBillWave,
} from "react-icons/fa";

interface Activity {
  id: string;
  type: "shop" | "deliverer" | "payment";
  action: "created" | "verified" | "blocked" | "payment";
  title: string;
  description: string;
  timestamp: string;
  status: "success" | "warning" | "error";
}

interface RecentActivityProps {
  activities: Activity[];
}

const RecentActivity: React.FC<RecentActivityProps> = ({ activities }) => {
  const getIcon = (type: string) => {
    switch (type) {
      case "shop":
        return <FaStore className="w-5 h-5" />;
      case "deliverer":
        return <FaMotorcycle className="w-5 h-5" />;
      case "payment":
        return <FaMoneyBillWave className="w-5 h-5" />;
      default:
        return <FaStore className="w-5 h-5" />;
    }
  };

  const getStatusColor = (status: string) => {
    switch (status) {
      case "success":
        return "text-green-600 bg-green-100";
      case "warning":
        return "text-yellow-600 bg-yellow-100";
      case "error":
        return "text-red-600 bg-red-100";
      default:
        return "text-gray-600 bg-gray-100";
    }
  };

  const formatTime = (timestamp: string) => {
    const date = new Date(timestamp);
    const now = new Date();
    const diffInHours = Math.floor(
      (now.getTime() - date.getTime()) / (1000 * 60 * 60)
    );

    if (diffInHours < 1) {
      return "À l'instant";
    } else if (diffInHours < 24) {
      return `Il y a ${diffInHours}h`;
    } else {
      return date.toLocaleDateString("fr-FR");
    }
  };

  return (
    <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-100">
      <h2 className="text-xl font-semibold text-gray-900 mb-4">
        Activités récentes
      </h2>

      {activities.length === 0 ? (
        <div className="text-center py-8 text-gray-500">
          <p>Aucune activité récente</p>
        </div>
      ) : (
        <div className="space-y-4">
          {activities.slice(0, 5).map((activity) => (
            <div
              key={activity.id}
              className="flex items-start space-x-3 p-3 rounded-lg hover:bg-gray-50 transition-colors"
            >
              <div
                className={`p-2 rounded-full ${getStatusColor(
                  activity.status
                )}`}
              >
                {getIcon(activity.type)}
              </div>
              <div className="flex-1 min-w-0">
                <p className="text-sm font-medium text-gray-900">
                  {activity.title}
                </p>
                <p className="text-xs text-gray-600 mt-1">
                  {activity.description}
                </p>
                <p className="text-xs text-gray-400 mt-2">
                  {formatTime(activity.timestamp)}
                </p>
              </div>
            </div>
          ))}
        </div>
      )}

      {activities.length > 5 && (
        <div className="mt-4 pt-4 border-t border-gray-200">
          <button className="text-sm text-yellow-600 hover:text-yellow-700 font-medium">
            Voir toutes les activités
          </button>
        </div>
      )}
    </div>
  );
};

export default RecentActivity;
