import React from "react";
import { Navigate } from "react-router-dom";

const ProtectedRoute = ({ children, role }) => {
  const storedRole = localStorage.getItem("role");
  if (!storedRole || (role && storedRole !== role)) {
    return <Navigate to="/login" />;
  }
  return children;
};

export default ProtectedRoute;
