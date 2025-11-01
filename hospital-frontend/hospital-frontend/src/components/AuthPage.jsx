import React, { useState } from "react";
import Login from "./Login";
import Register from "./Register";
import bgImage from "./Mainwallpaper.jpg"; 

const AuthPage = () => {
  const [showLogin, setShowLogin] = useState(true);

  const containerStyle = {
    minHeight: "100vh",
    width: "100%",
    display: "flex",
    justifyContent: "center",
    alignItems: "center",
    backgroundImage: `url(${bgImage})`,
    backgroundSize: "cover",
    backgroundPosition: "center",
    position: "relative",
    fontFamily: "Arial, sans-serif",
  };

  const overlayStyle = {
    position: "absolute",
    top: 0,
    left: 0,
    width: "100%",
    height: "100%",
    backgroundColor: "rgba(0, 0, 0, 0.5)",
    zIndex: 0,
  };

  const cardStyle = {
    width: "400px",
    backgroundColor: "rgba(255, 255, 255, 0.9)", 
    padding: "30px",
    borderRadius: "15px",
    boxShadow: "0 8px 24px rgba(0,0,0,0.3)",
    textAlign: "center",
    zIndex: 1,
  };

  const buttonContainerStyle = {
    display: "flex",
    justifyContent: "center",
    marginBottom: "20px",
  };

  const toggleButtonStyle = (active) => ({
    flex: 1,
    padding: "12px",
    cursor: "pointer",
    backgroundColor: active ? "#4CAF50" : "#e0e0e0",
    color: active ? "white" : "#333",
    border: "none",
    borderRadius: "8px",
    fontSize: "16px",
    fontWeight: "bold",
    transition: "all 0.3s ease",
    margin: "0 5px",
  });

  const headingStyle = {
    marginBottom: "20px",
    color: "#333",
  };

  return (
    <div style={containerStyle}>
      <div style={overlayStyle}></div>

      <div style={cardStyle}>
        <h2 style={headingStyle}>
          {showLogin ? "Welcome Back" : "Create an Account"}
        </h2>

        <div style={buttonContainerStyle}>
          <button
            onClick={() => setShowLogin(true)}
            style={toggleButtonStyle(showLogin)}
          >
            Login
          </button>
          <button
            onClick={() => setShowLogin(false)}
            style={toggleButtonStyle(!showLogin)}
          >
            Register
          </button>
        </div>

        {/* Auth Forms */}
        {showLogin ? <Login /> : <Register />}
      </div>
    </div>
  );
};

export default AuthPage;
