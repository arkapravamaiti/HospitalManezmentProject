import React, { useState, useEffect } from "react";
import axios from "axios";
import { ADMIN_BASE } from "../utils/api";

const PatientHistory = () => {
  const [history, setHistory] = useState([]);
  const [date, setDate] = useState("");
  const [error, setError] = useState("");
  const token = localStorage.getItem("token");

  const fetchHistory = async () => {
    try {
      const url = date
        ? `${ADMIN_BASE}/patientHistory?date=${date}`
        : `${ADMIN_BASE}/patientHistory`;
      const res = await axios.get(url, { headers: { Authorization: `Bearer ${token}` } });
      setHistory(res.data);
      setError("");
    } catch (err) {
      console.error(err);
      setError("Failed to fetch patient history");
    }
  };

  useEffect(() => { fetchHistory(); }, [date]);

  return (
    <div style={styles.container}>
      <h2 style={styles.title}>Patient History</h2>

      <div style={styles.filter}>
        <label style={styles.label}>Select Date:</label>
        <input
          type="date"
          value={date}
          onChange={(e) => setDate(e.target.value)}
          style={styles.input}
        />
      </div>

      {error && <p style={styles.error}>{error}</p>}

      {history.length === 0 ? (
        <p style={styles.noRecords}>No records found</p>
      ) : (
        <table style={styles.table}>
          <thead>
            <tr>
              <th style={styles.th}>Patient ID</th>
              <th style={styles.th}>Appointment ID</th>
              <th style={styles.th}>Date & Time</th>
            </tr>
          </thead>
          <tbody>
            {history.map((h, idx) => (
              <tr key={idx} style={idx % 2 === 0 ? styles.evenRow : styles.oddRow}>
                <td style={styles.td}>{h.patientId}</td>
                <td style={styles.td}>{h.id}</td>
                <td style={styles.td}>{new Date(h.dateTime).toLocaleString()}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </div>
  );
};

const styles = {
  container: {
    width: "90%",
    margin: "50px auto",
    fontFamily: "'Segoe UI', Tahoma, Geneva, Verdana, sans-serif",
    backgroundColor: "#fff",
    padding: "20px",
    borderRadius: "10px",
    boxShadow: "0 4px 15px rgba(0,0,0,0.1)",
  },
  title: {
    textAlign: "center",
    marginBottom: "20px",
    color: "#333",
  },
  filter: {
    display: "flex",
    justifyContent: "center",
    alignItems: "center",
    marginBottom: "20px",
    gap: "10px",
  },
  label: { fontWeight: "600" },
  input: {
    padding: "8px",
    borderRadius: "6px",
    border: "1px solid #ccc",
    minWidth: "180px",
  },
  table: {
    width: "100%",
    borderCollapse: "separate",
    borderSpacing: "0",
    textAlign: "left",
    fontSize: "0.95rem",
  },
  th: {
    padding: "12px",
    backgroundColor: "#4CAF50",
    color: "#fff",
    fontWeight: "600",
    borderTopLeftRadius: "8px",
    borderTopRightRadius: "8px",
  },
  td: { padding: "10px" },
  evenRow: { backgroundColor: "#f9f9f9", transition: "0.2s" },
  oddRow: { backgroundColor: "#ffffff", transition: "0.2s" },
  noRecords: { textAlign: "center", fontStyle: "italic", color: "#555" },
  error: { color: "red", textAlign: "center", marginBottom: "10px" },
};

export default PatientHistory;
