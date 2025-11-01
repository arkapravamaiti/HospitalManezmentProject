import React, { useState, useEffect } from "react";
import axios from "axios";
import { PATIENT_BASE } from "../utils/api";

const BookAppointment = () => {
  const [doctors, setDoctors] = useState([]);
  const [doctorId, setDoctorId] = useState("");
  const [dateTime, setDateTime] = useState("");
  const [precondition, setPrecondition] = useState("");
  const [message, setMessage] = useState("");

  const token = localStorage.getItem("token");

  useEffect(() => {
    axios
      .get(`${PATIENT_BASE}/doctors`, {
        headers: { Authorization: `Bearer ${token}` },
      })
      .then((res) => setDoctors(res.data))
      .catch((err) => console.error(err));
  }, [token]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!doctorId || !dateTime || !precondition) {
      setMessage("Please fill all fields");
      return;
    }

    try {
      await axios.post(
        `${PATIENT_BASE}/book`,
        { doctorId, dateTime, precondition },
        { headers: { Authorization: `Bearer ${token}` } }
      );
      setMessage("Appointment booked successfully!");
      setDoctorId("");
      setDateTime("");
      setPrecondition("");
    } catch (err) {
      console.error(err);
      setMessage("Error booking appointment");
    }
  };

  return (
    <div style={styles.container}>
      <h2>Book Appointment</h2>
      <form onSubmit={handleSubmit} style={styles.form}>
        <select
          value={doctorId}
          onChange={(e) => setDoctorId(e.target.value)}
          style={styles.input}
        >
          <option value="">Select Doctor</option>
          {doctors.map((doc) => (
            <option key={doc.id} value={doc.id}>
              {doc.name} - {doc.specialty || "General"}
            </option>
          ))}
        </select>
        <input
          type="datetime-local"
          value={dateTime}
          onChange={(e) => setDateTime(e.target.value)}
          style={styles.input}
        />
        <textarea
          placeholder="Precondition / Reason"
          value={precondition}
          onChange={(e) => setPrecondition(e.target.value)}
          style={styles.textarea}
        />
        <button type="submit" style={styles.button}>
          Book
        </button>
      </form>
      {message && <p style={styles.message}>{message}</p>}
    </div>
  );
};

const styles = {
  container: { maxWidth: "500px", margin: "50px auto", textAlign: "center" },
  form: { display: "flex", flexDirection: "column", gap: "10px" },
  input: { padding: "10px", fontSize: "16px" },
  textarea: { padding: "10px", fontSize: "16px", minHeight: "80px" },
  button: {
    padding: "10px 20px",
    fontSize: "16px",
    cursor: "pointer",
    backgroundColor: "#4CAF50",
    color: "#fff",
    border: "none",
  },
  message: { marginTop: "10px", color: "green" },
};

export default BookAppointment;
