import React, { useState, useEffect } from "react";
import axios from "axios";
import { ADMIN_BASE } from "../utils/api";
import PatientHistory from "./PatientHistory";
import bgImage from "./Doctor1image.jpg"; 

const AdminDashboard = () => {
  const [name, setName] = useState("");
  const [speciality, setSpeciality] = useState("");
  const [contact, setContact] = useState("");
  const [message, setMessage] = useState("");
  const [email, setEmail] = useState("");  
  const [password, setPassword] = useState("");
  const [activeTab, setActiveTab] = useState("onboard");
  const [doctors, setDoctors] = useState([]);
  const token = localStorage.getItem("token");

  const handleLogout = () => {
    localStorage.removeItem("token");
    localStorage.removeItem("role");
    window.location.href = "/";
  };

  const fetchDoctors = async () => {
    try {
      const res = await axios.get(`${ADMIN_BASE}/availableDoctors`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      setDoctors(res.data);
    } catch (err) {
      console.error(err);
    }
  };

  useEffect(() => {
    if (activeTab === "doctors") {
      fetchDoctors();
    }
  }, [activeTab]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!name || !speciality || !contact) {
      setMessage("All fields are required");
      return;
    }

    try {
      await axios.post(
        `${ADMIN_BASE}/doctors`,
        { name, speciality, contact, email, password },
        { headers: { Authorization: `Bearer ${token}` } }
      );
      setMessage("Doctor onboarded successfully!");
      setName("");
      setSpeciality("");
      setContact("");
      setEmail("");
      setPassword("");
    } catch (err) {
      console.error(err);
      setMessage("Error onboarding doctor");
    }
  };

  return (
    <div style={styles.background}>
      <div style={styles.container}>
        {/* Top bar */}
        <div style={styles.topBar}>
          <h2 style={styles.title}>Admin Dashboard</h2>
          <button onClick={handleLogout} style={styles.logoutButton}>
            Logout
          </button>
        </div>

        {/* Tabs */}
        <div style={styles.tabContainer}>
          <button
            style={activeTab === "onboard" ? styles.activeTab : styles.tab}
            onClick={() => setActiveTab("onboard")}
          >
            Doctor Onboarding
          </button>
          <button
            style={activeTab === "history" ? styles.activeTab : styles.tab}
            onClick={() => setActiveTab("history")}
          >
            Patient History
          </button>
          <button
            style={activeTab === "doctors" ? styles.activeTab : styles.tab}
            onClick={() => setActiveTab("doctors")}
          >
            Available Doctors
          </button>
        </div>

        {/* Content */}
        <div style={{ marginTop: "30px" }}>
          {/* Onboard Doctor */}
          {activeTab === "onboard" && (
            <div style={styles.card}>
              <h3>Onboard Doctor</h3>
              <form onSubmit={handleSubmit} style={styles.form}>
                <input
                  type="text"
                  placeholder="Name"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  style={styles.input}
                />
                <input
                  type="text"
                  placeholder="Speciality"
                  value={speciality}
                  onChange={(e) => setSpeciality(e.target.value)}
                  style={styles.input}
                />
                <input
                  type="text"
                  placeholder="Contact"
                  value={contact}
                  onChange={(e) => setContact(e.target.value)}
                  style={styles.input}
                />
                <input
                  type="email"
                  placeholder="Email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  style={styles.input}
                />
                <input
                  type="password"
                  placeholder="Password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  style={styles.input}
                />
                <button type="submit" style={styles.button}>
                  Add Doctor
                </button>
              </form>
              {message && <p style={{ marginTop: "10px", color: "green" }}>{message}</p>}
            </div>
          )}

          {/* Patient History */}
          {activeTab === "history" && (
            <div style={styles.card}>
              <PatientHistory />
            </div>
          )}

          {/* Available Doctors */}
          {activeTab === "doctors" && (
            <div style={styles.card}>
              <h3>Available Doctors</h3>
              {doctors.length === 0 ? (
                <p>No doctors found</p>
              ) : (
                <table style={styles.table}>
                  <thead>
                    <tr>
                      <th style={styles.th}>Name</th>
                      <th style={styles.th}>Speciality</th>
                      <th style={styles.th}>Contact</th>
                    </tr>
                  </thead>
                  <tbody>
                    {doctors.map((doc, idx) => (
                      <tr
                        key={idx}
                        style={idx % 2 === 0 ? styles.evenRow : styles.oddRow}
                      >
                        <td style={styles.td}>{doc.name}</td>
                        <td style={styles.td}>{doc.speciality}</td>
                        <td style={styles.td}>{doc.contact}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              )}
            </div>
          )}
        </div>

        {/* Footer */}
        <footer style={styles.footer}>
          © {new Date().getFullYear()} Hospital Management System. All rights reserved.
        </footer>
      </div>
    </div>
  );
};

const styles = {
  background: {
    minHeight: "100vh",
    width: "100%",
    backgroundImage: `url(${bgImage})`,
    backgroundSize: "cover",
    backgroundPosition: "center",
    display: "flex",
    justifyContent: "center",
    alignItems: "flex-start",
    padding: "30px",
    boxSizing: "border-box",
  },
  container: {
    width: "100%",
    maxWidth: "1100px",
    backgroundColor: "rgba(255, 255, 255, 0.9)", 
    padding: "20px",
    borderRadius: "15px",
    backdropFilter: "blur(6px)",
    boxShadow: "0 4px 12px rgba(0,0,0,0.3)",
  },
  topBar: {
    display: "flex",
    justifyContent: "space-between",
    alignItems: "center",
    marginBottom: "20px",
    padding: "10px 15px",
    background: "linear-gradient(135deg,#4e54c8,#8f94fb)",
    borderRadius: "12px",
    color: "#fff",
  },
  title: {
    margin: 0,
    fontWeight: "bold",
    color: "#333",
  },
  logoutButton: {
    padding: "10px 16px",
    backgroundColor: "#f44336",
    color: "#fff",
    border: "none",
    borderRadius: "8px",
    cursor: "pointer",
    fontWeight: "bold",
  },
  tabContainer: {
    display: "flex",
    gap: "10px",
    flexWrap: "wrap",
  },
  tab: {
    padding: "10px 20px",
    cursor: "pointer",
    backgroundColor: "#f2f2f2",
    border: "1px solid #ccc",
    borderRadius: "6px",
    fontWeight: "500",
  },
  activeTab: {
    padding: "10px 20px",
    cursor: "pointer",
    backgroundColor: "#4CAF50",
    color: "#fff",
    border: "1px solid #4CAF50",
    borderRadius: "6px",
    fontWeight: "500",
  },
  card: {
    backgroundColor: "rgba(255,255,255,0.95)",
    padding: "20px",
    borderRadius: "12px",
    boxShadow: "0 3px 8px rgba(0,0,0,0.1)",
    marginBottom: "20px",
  },
  form: { display: "flex", flexDirection: "column", gap: "12px" },
  input: {
    padding: "12px",
    fontSize: "15px",
    borderRadius: "8px",
    border: "1px solid #ccc",
    outline: "none",
  },
  button: {
    padding: "12px 20px",
    fontSize: "16px",
    cursor: "pointer",
    backgroundColor: "#4CAF50",
    color: "#fff",
    border: "none",
    borderRadius: "8px",
    fontWeight: "bold",
  },
  table: {
    width: "100%",
    borderCollapse: "collapse",
    marginTop: "15px",
  },
  th: {
    padding: "12px",
    backgroundColor: "#4CAF50",
    color: "#fff",
    fontWeight: "600",
    textAlign: "left",
  },
  td: { padding: "10px", borderBottom: "1px solid #ddd" },
  evenRow: { backgroundColor: "#f9f9f9" },
  oddRow: { backgroundColor: "#ffffff" },
  footer: {
    marginTop: "30px",
    textAlign: "center",
    padding: "10px",
    fontSize: "14px",
    color: "#555",
  },
};

export default AdminDashboard;
