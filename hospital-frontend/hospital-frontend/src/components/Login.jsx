import React, { useState } from "react";
import axios from "axios";
import { AUTH_BASE } from "../utils/api";
import { useNavigate } from "react-router-dom";

const Login = () => {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [message, setMessage] = useState("");
  const [loading, setLoading] = useState(false);
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    setMessage("");
    setLoading(true);

    if (!username.trim() || !password.trim()) {
      setMessage("Username and password cannot be empty");
      setLoading(false);
      return;
    }

    try {
      const res = await axios.post(`${AUTH_BASE}/authenticate`, {
        username: username.trim(),
        password: password.trim(),
      });

      const { token, role } = res.data;

      if (!token || !role) {
        setMessage("Invalid server response");
        setLoading(false);
        return;
      }

      localStorage.setItem("token", token);
      localStorage.setItem("role", role);

      setMessage("Login successful");
      setLoading(false);

      if (role === "DOCTOR") navigate("/doctor");
      else if (role === "PATIENT") navigate("/patient");
      else if (role === "ADMIN") navigate("/admin");
      else navigate("/");
    } catch (err) {
  console.error(err);
      if (err.response && err.response.status === 401) {
        setMessage("Invalid credentials");
      } else {
        setMessage("Server error. Please try again later.");
      }
      setLoading(false);
    }
  };

  // 🔹 Styles
  const formStyle = {
    display: "flex",
    flexDirection: "column",
    gap: "15px",
    width: "100%",
  };

  const inputStyle = {
    padding: "12px 15px",
    fontSize: "16px",
    borderRadius: "8px",
    border: "1px solid #ccc",
    outline: "none",
    transition: "border-color 0.3s",
  };

  const buttonStyle = {
    padding: "12px",
    fontSize: "16px",
    fontWeight: "bold",
    color: "white",
    backgroundColor: "#4CAF50",
    border: "none",
    borderRadius: "8px",
    cursor: "pointer",
    transition: "background-color 0.3s ease",
  };

  const buttonDisabledStyle = {
    ...buttonStyle,
    backgroundColor: "#999",
    cursor: "not-allowed",
  };

  const headingStyle = {
    marginBottom: "10px",
    color: "#333",
  };

  const messageStyle = {
    fontSize: "14px",
    color: message.includes("success") ? "green" : "red",
    marginTop: "10px",
  };

  return (
    <div style={{ width: "100%", textAlign: "center" }}>
      <h2 style={headingStyle}>Login</h2>
      <form onSubmit={handleSubmit} style={formStyle}>
        <input
          placeholder="E-Mail"
          value={username}
          onChange={(e) => setUsername(e.target.value)}
          style={inputStyle}
          onFocus={(e) => (e.target.style.borderColor = "#4CAF50")}
          onBlur={(e) => (e.target.style.borderColor = "#ccc")}
        />
        <input
          placeholder="Password"
          type="password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          style={inputStyle}
          onFocus={(e) => (e.target.style.borderColor = "#4CAF50")}
          onBlur={(e) => (e.target.style.borderColor = "#ccc")}
        />
        <button
          type="submit"
          style={loading ? buttonDisabledStyle : buttonStyle}
          disabled={loading}
          onMouseOver={(e) =>
            !loading && (e.target.style.backgroundColor = "#45A049")
          }
          onMouseOut={(e) =>
            !loading && (e.target.style.backgroundColor = "#4CAF50")
          }
        >
          {loading ? "Logging in..." : "Login"}
        </button>
      </form>
      {message && <p style={messageStyle}>{message}</p>}
    </div>
  );
};

export default Login;
