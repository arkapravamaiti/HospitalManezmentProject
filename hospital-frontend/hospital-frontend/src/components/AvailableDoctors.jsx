import React, { useState, useEffect } from "react";
import axios from "axios";
import { ADMIN_BASE } from "../utils/api";

const AvailableDoctors = () => {
  const [doctors, setDoctors] = useState([]);
  const [error, setError] = useState("");
  const token = localStorage.getItem("token");

  useEffect(() => {
    axios
      .get(`${ADMIN_BASE}/availableDoctors`, {
        headers: { Authorization: `Bearer ${token}` },
      })
      .then((res) => setDoctors(res.data))
      .catch((err) => setError("Unable to fetch doctors"));
  }, [token]);

  return (
    <div style={styles.container}>
      <h2>Available Doctors</h2>
      {error && <p style={{ color: "red" }}>{error}</p>}
      <div style={styles.grid}>
        {doctors.map((doc) => (
          <div key={doc.id} style={styles.card}>
            <h3>{doc.name}</h3>
            <p>Specialty: {doc.specialty || "General"}</p>
            <p>Email: {doc.email || "N/A"}</p>
          </div>
        ))}
      </div>
    </div>
  );
};

const styles = {
  container: { maxWidth: "800px", margin: "50px auto", textAlign: "center" },
  grid: { display: "flex", flexWrap: "wrap", gap: "20px", justifyContent: "center" },
  card: {
    padding: "20px",
    border: "1px solid #ccc",
    borderRadius: "8px",
    width: "200px",
    textAlign: "center",
  },
};

export default AvailableDoctors;
