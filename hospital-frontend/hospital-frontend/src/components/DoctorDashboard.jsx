import React, { useEffect, useState } from "react";
import axios from "axios";
import { PATIENT_BASE, DOCTOR_BASE } from "../utils/api";
import { jwtDecode } from "jwt-decode";
import bgImage from "./doctorjpimage.jpg";

const DoctorDashboard = () => {
  const [doctorEmail, setDoctorEmail] = useState("");
  const [patients, setPatients] = useState([]);
  const [selectedPatient, setSelectedPatient] = useState(null);
  const [notes, setNotes] = useState("");
  const [prescription, setPrescription] = useState("");
  const token = localStorage.getItem("token");

  // Logout
  const handleLogout = () => {
    localStorage.removeItem("token");
    window.location.href = "/login";
  };

  // Decode JWT
  useEffect(() => {
    if (token) {
      const decoded = jwtDecode(token);
      setDoctorEmail(decoded.sub);
    }
  }, [token]);

  // Fetch available patients
  const fetchPatients = () => {
    axios
      .get(`${PATIENT_BASE}/available-patients`, {
        headers: { Authorization: `Bearer ${token}` },
      })
      .then((res) => setPatients(res.data))
      .catch((err) => console.error(err));
  };

  useEffect(() => {
    if (doctorEmail) fetchPatients();
  }, [doctorEmail]);

  // Submit diagnosis & prescription
  const handleDiagnose = () => {
    if (!notes.trim() || !prescription.trim())
      return alert("All fields are required");

    axios
      .post(
        `${DOCTOR_BASE}/diagnose`,
        {
          appointmentId: selectedPatient.id,
          notes,
          prescription,
        },
        { headers: { Authorization: `Bearer ${token}` } }
      )
      .then(() => {
        alert("Diagnosis and prescription submitted!");
        setNotes("");
        setPrescription("");
        setSelectedPatient(null);
        fetchPatients();
      })
      .catch((err) => {
        console.error(err);
        alert("Error submitting diagnosis. Check console.");
      });
  };

  return (
    <div style={styles.background}>
      <div style={styles.container}>
        {/* Top Bar */}
        <div style={styles.topBar}>
          <h2 style={styles.title}>Doctor Dashboard</h2>
          <div style={styles.userBox}>
            <span style={styles.doctorName}>
              👨‍⚕️ {doctorEmail || "Doctor"}
            </span>
            <button style={styles.logoutButton} onClick={handleLogout}>
              Logout
            </button>
          </div>
        </div>

        <h3 style={{ textAlign: "center", marginBottom: "15px" }}>
          Available Patients
        </h3>

        {/* Patient Grid */}
        <div style={styles.grid}>
          {patients.length > 0 ? (
            patients.map((p) => (
              <div key={p.id} style={styles.card}>
                <p>
                  <strong>Email:</strong> {p.patientId}
                </p>
                <p>
                  <strong>Appointment Date:</strong>{" "}
                  {new Date(p.dateTime).toLocaleString()}
                </p>
                <p>
                  <strong>Precondition:</strong> {p.precondition}
                </p>
                <div style={{ marginTop: "10px" }}>
                  <button
                    style={styles.diagnoseButton}
                    onClick={() => setSelectedPatient(p)}
                  >
                    Diagnose
                  </button>
                </div>
              </div>
            ))
          ) : (
            <p>No patients available.</p>
          )}
        </div>

        {/* Diagnose Form */}
        {selectedPatient && (
          <div style={styles.diagnoseForm}>
            <h3>Diagnose Patient: {selectedPatient.patientId}</h3>
            <p>
              <strong>Precondition:</strong> {selectedPatient.precondition}
            </p>
            <label style={styles.label}>
              Diagnosis:
              <input
                type="text"
                value={notes}
                onChange={(e) => setNotes(e.target.value)}
                style={styles.input}
              />
            </label>
            <label style={styles.label}>
              Prescription:
              <input
                type="text"
                value={prescription}
                onChange={(e) => setPrescription(e.target.value)}
                style={styles.input}
              />
            </label>
            <div>
              <button style={styles.submitButton} onClick={handleDiagnose}>
                Submit
              </button>
              <button
                style={styles.cancelButton}
                onClick={() => setSelectedPatient(null)}
              >
                Cancel
              </button>
            </div>
          </div>
        )}

        {/* Footer */}
        <footer style={styles.footer}>
          © {new Date().getFullYear()} Hospital Portal. All rights reserved.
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
    fontSize: "22px",
  },
  userBox: {
    display: "flex",
    alignItems: "center",
    gap: "15px",
  },
  doctorName: {
    fontSize: "16px",
    fontWeight: "500",
  },
  logoutButton: {
    padding: "8px 16px",
    backgroundColor: "#f44336",
    color: "#fff",
    border: "none",
    borderRadius: "8px",
    cursor: "pointer",
    fontWeight: "bold",
  },
  grid: {
    display: "grid",
    gridTemplateColumns: "repeat(auto-fill, minmax(250px, 1fr))",
    gap: "20px",
    marginTop: "20px",
  },
  card: {
    backgroundColor: "rgba(255,255,255,0.95)",
    padding: "15px",
    borderRadius: "12px",
    boxShadow: "0 3px 8px rgba(0,0,0,0.1)",
    transition: "transform 0.2s",
  },
  diagnoseButton: {
    padding: "8px 12px",
    backgroundColor: "#4CAF50",
    color: "#fff",
    border: "none",
    borderRadius: "6px",
    cursor: "pointer",
  },
  diagnoseForm: {
    marginTop: "30px",
    backgroundColor: "rgba(255,255,255,0.95)",
    padding: "20px",
    borderRadius: "12px",
    boxShadow: "0 3px 6px rgba(0,0,0,0.1)",
  },
  label: {
    display: "block",
    marginBottom: "15px",
    fontWeight: "500",
  },
  input: {
    width: "100%",
    padding: "10px",
    marginTop: "5px",
    borderRadius: "8px",
    border: "1px solid #ccc",
    outline: "none",
    fontSize: "15px",
  },
  submitButton: {
    padding: "10px 16px",
    backgroundColor: "#4CAF50",
    color: "#fff",
    border: "none",
    borderRadius: "8px",
    cursor: "pointer",
    fontWeight: "bold",
  },
  cancelButton: {
    padding: "10px 16px",
    backgroundColor: "#f44336",
    color: "#fff",
    border: "none",
    borderRadius: "8px",
    cursor: "pointer",
    fontWeight: "bold",
    marginLeft: "10px",
  },
  footer: {
    marginTop: "30px",
    textAlign: "center",
    padding: "10px",
    fontSize: "14px",
    color: "#555",
  },
};

export default DoctorDashboard;
