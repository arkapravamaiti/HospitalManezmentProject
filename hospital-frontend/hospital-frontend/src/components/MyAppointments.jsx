import React, { useState, useEffect } from "react";
import axios from "axios";
import { PATIENT_BASE } from "../utils/api";

const MyAppointments = () => {
  const [appointments, setAppointments] = useState([]);
  const [error, setError] = useState("");
  const token = localStorage.getItem("token");

  useEffect(() => {
    axios
      .get(`${PATIENT_BASE}/appointments`, {
        headers: { Authorization: `Bearer ${token}` },
      })
      .then((res) => setAppointments(res.data))
      .catch((err) => setError("Unable to fetch appointments"));
  }, [token]);

  return (
    <div style={styles.container}>
      <h2>My Appointments</h2>
      {error && <p style={{ color: "red" }}>{error}</p>}
      {appointments.length === 0 ? (
        <p>No appointments found</p>
      ) : (
        <table style={styles.table}>
          <thead>
            <tr>
              <th>Date</th>
              <th>Doctor</th>
              <th>Precondition</th>
              <th>Status</th>
            </tr>
          </thead>
          <tbody>
            {appointments.map((app) => (
              <tr key={app.id}>
                <td>{new Date(app.dateTime).toLocaleString()}</td>
                <td>{app.doctorId}</td>
                <td>{app.precondition}</td>
                <td>{app.prescriptionGiven ? "Treated" : "Pending"}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </div>
  );
};

const styles = {
  container: { maxWidth: "800px", margin: "50px auto", textAlign: "center" },
  table: {
    width: "100%",
    borderCollapse: "collapse",
    marginTop: "20px",
  },
  th: { border: "1px solid #ccc", padding: "10px", backgroundColor: "#f2f2f2" },
  td: { border: "1px solid #ccc", padding: "10px" },
};

export default MyAppointments;
