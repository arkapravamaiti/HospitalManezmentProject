import React, { useEffect, useState } from "react";
import axios from "axios";
import { PATIENT_BASE, ADMIN_BASE } from "../utils/api";
import { jwtDecode } from "jwt-decode";
import bgImage from "./PatientDashboardimage.jpg"; // same bg image

const PatientDashboard = () => {
  const [patientEmail, setPatientEmail] = useState("");
  const [doctors, setDoctors] = useState([]);
  const [precondition, setPrecondition] = useState("");
  const [appointments, setAppointments] = useState([]);
  const [activeTab, setActiveTab] = useState("book");
  const token = localStorage.getItem("token");

  // Logout handler
  const handleLogout = () => {
    localStorage.removeItem("token");
    window.location.href = "/login";
  };

  // Decode JWT to get email
  useEffect(() => {
    if (token) {
      const decoded = jwtDecode(token);
      setPatientEmail(decoded.sub);
    }
  }, [token]);

  // Fetch appointments + doctors
  useEffect(() => {
    if (!token) return;

    axios
      .get(`${PATIENT_BASE}/my-appointments`, {
        headers: { Authorization: `Bearer ${token}` },
      })
      .then((res) => setAppointments(res.data))
      .catch((err) => console.error(err));

    axios
      .get(`${ADMIN_BASE}/availableDoctors`, {
        headers: { Authorization: `Bearer ${token}` },
      })
      .then((res) => setDoctors(res.data))
      .catch((err) => console.error(err));
  }, [token]);

  // Book appointment
  const handleBookAppointment = () => {
    if (!precondition.trim()) return alert("Precondition is required");

    axios
      .post(
        `${PATIENT_BASE}/book`,
        { precondition, patientId: patientEmail },
        { headers: { Authorization: `Bearer ${token}` } }
      )
      .then((res) => {
        alert("Appointment booked!");
        setAppointments([...appointments, { appointment: res.data, diagnosis: [] }]);
        setPrecondition("");
      })
      .catch((err) => console.error(err));
  };

  return (
    <div style={styles.background}>
      <div style={styles.container}>
        {/* Top bar */}
        <div style={styles.topBar}>
          <h2 style={styles.title}>Welcome, {patientEmail}</h2>
          <button style={styles.logoutButton} onClick={handleLogout}>
            Logout
          </button>
        </div>

        {/* Tabs */}
        <div style={styles.tabContainer}>
          <button
            style={activeTab === "book" ? styles.activeTab : styles.tab}
            onClick={() => setActiveTab("book")}
          >
            Book Appointment
          </button>
          <button
            style={activeTab === "doctors" ? styles.activeTab : styles.tab}
            onClick={() => setActiveTab("doctors")}
          >
            Available Doctors
          </button>
          <button
            style={activeTab === "appointments" ? styles.activeTab : styles.tab}
            onClick={() => setActiveTab("appointments")}
          >
            My Appointments
          </button>
        </div>

        {/* Content */}
        <div style={{ marginTop: "30px" }}>
          {activeTab === "book" && (
            <div>
              <h3>Book an Appointment</h3>
              <input
                type="text"
                placeholder="Precondition / Reason"
                value={precondition}
                onChange={(e) => setPrecondition(e.target.value)}
                style={styles.input}
              />
              <button onClick={handleBookAppointment} style={styles.button}>
                Book
              </button>
            </div>
          )}

          {activeTab === "doctors" && (
            <div>
              <h3>Available Doctors</h3>
              <div style={styles.grid}>
                {doctors.map((doc) => (
                  <div key={doc.id} style={styles.card}>
                    <h4>{doc.name}</h4>
                    <p>
                      <strong>Speciality:</strong> {doc.speciality}
                    </p>
                    <p>
                      <strong>Contact:</strong> {doc.contact}
                    </p>
                  </div>
                ))}
                {doctors.length === 0 && <p>No doctors available currently.</p>}
              </div>
            </div>
          )}

          {activeTab === "appointments" && (
            <div>
              <h3>Your Appointments</h3>
              <div style={styles.grid}>
                {appointments.map((item, idx) => {
                  const app = item.appointment || item;
                  const diag = item.diagnosis || [];
                  return (
                    <div key={idx} style={styles.card}>
                      <p>
                        <strong>Precondition:</strong> {app.precondition}
                      </p>
                      <p>
                        <strong>Date:</strong>{" "}
                        {new Date(app.dateTime).toLocaleString()}
                      </p>
                      <p>
                        <strong>Treated:</strong>{" "}
                        {app.prescriptionGiven ? "Yes" : "No"}
                      </p>
                      {/* <p>
                                  <strong>Prescription:</strong> {diag[0].prescription}
                                </p> */}
                      {diag.length > 0 && (
                          <div style={{ marginTop: "10px" }}>
                            {diag.map((d, i) => (
                              <div
                                key={i}
                                style={{
                                  borderTop: i !== 0 ? "1px solid #ddd" : "none",
                                  paddingTop: "5px",
                                }}
                              >
                                <p>
                                  <strong>Prescription:</strong> {d.prescription}
                                </p>
                              </div>
                            ))}
                          </div>
                        )}
                    </div>
                  );
                })}
                {appointments.length === 0 && <p>You have no appointments yet.</p>}
              </div>
            </div>
          )}
           {/* Footer */}
        <footer style={styles.footer}>
          © {new Date().getFullYear()} Hospital Portal. All rights reserved.
        </footer>
        </div>
      </div>
    </div>
  );
};

// 🔹 Modern Styles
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
    backgroundColor: "rgba(255, 255, 255, 0.9)", // glass effect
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
    color: "#333",
    fontWeight: "bold",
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
  input: {
    width: "80%",
    padding: "10px",
    marginRight: "10px",
    marginBottom: "10px",
    borderRadius: "8px",
    border: "1px solid #ccc",
    outline: "none",
  },
  button: {
    padding: "10px 16px",
    backgroundColor: "#4CAF50",
    color: "white",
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
    backgroundColor: "rgba(255,255,255,0.9)",
    padding: "15px",
    borderRadius: "12px",
    boxShadow: "0 3px 8px rgba(0,0,0,0.1)",
    transition: "transform 0.2s",
  },
  footer: {
    marginTop: "30px",
    textAlign: "center",
    padding: "10px",
    fontSize: "14px",
    color: "#555",
  },
};

export default PatientDashboard;
