import React, { useState } from "react";
import axios from "axios";
import { PATIENT_BASE } from "../utils/api";
import { useNavigate } from "react-router-dom";

const Register = () => {
  const [name, setName] = useState("");
  const [address, setAddress] = useState("");
  const [age, setAge] = useState("");
  const [identificationNo, setIdentificationNo] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [message, setMessage] = useState("");
  const [loading, setLoading] = useState(false);

  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    setMessage("");
    setLoading(true);

    if (!name || !address || !age || !identificationNo || !email || !password) {
      setMessage("All fields are required");
      setLoading(false);
      return;
    }

    try {
      const res = await axios.post(`${PATIENT_BASE}/register`, {
        name,
        address,
        age: parseInt(age),
        identificationNo,
        email,
        password,
      });

      setMessage("Registration successful! Please login.");
      setLoading(false);
      navigate("/login");
    } catch (err) {
      console.error(err);
      setMessage(
        err.response?.data || "Server error. Please try again later."
      );
      setLoading(false);
    }
  };

  // 🔹 Styles (same as Login.jsx)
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
      <h2 style={headingStyle}>Register</h2>
      <form onSubmit={handleSubmit} style={formStyle}>
        <input
          placeholder="Name"
          value={name}
          onChange={(e) => setName(e.target.value)}
          style={inputStyle}
          onFocus={(e) => (e.target.style.borderColor = "#4CAF50")}
          onBlur={(e) => (e.target.style.borderColor = "#ccc")}
        />
        <input
          placeholder="Address"
          value={address}
          onChange={(e) => setAddress(e.target.value)}
          style={inputStyle}
          onFocus={(e) => (e.target.style.borderColor = "#4CAF50")}
          onBlur={(e) => (e.target.style.borderColor = "#ccc")}
        />
        <input
          placeholder="Age"
          type="number"
          value={age}
          onChange={(e) => setAge(e.target.value)}
          style={inputStyle}
          onFocus={(e) => (e.target.style.borderColor = "#4CAF50")}
          onBlur={(e) => (e.target.style.borderColor = "#ccc")}
        />
        <input
          placeholder="Identification No"
          value={identificationNo}
          onChange={(e) => setIdentificationNo(e.target.value)}
          style={inputStyle}
          onFocus={(e) => (e.target.style.borderColor = "#4CAF50")}
          onBlur={(e) => (e.target.style.borderColor = "#ccc")}
        />
        <input
          placeholder="Email"
          type="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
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
          disabled={loading}
          style={loading ? buttonDisabledStyle : buttonStyle}
          onMouseOver={(e) =>
            !loading && (e.target.style.backgroundColor = "#45A049")
          }
          onMouseOut={(e) =>
            !loading && (e.target.style.backgroundColor = "#4CAF50")
          }
        >
          {loading ? "Registering..." : "Register"}
        </button>
      </form>
      {message && <p style={messageStyle}>{message}</p>}
    </div>
  );
};

export default Register;
