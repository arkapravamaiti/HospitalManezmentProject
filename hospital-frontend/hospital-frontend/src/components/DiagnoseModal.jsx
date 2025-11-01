import React, { useState } from "react";
import axios from "axios";
import { DOCTOR_BASE } from "../utils/api";
import "./DiagnoseModal.css"; 

const DiagnoseModal = ({ patient, onClose }) => {
  const [notes, setNotes] = useState("");
  const [prescription, setPrescription] = useState("");
  const [message, setMessage] = useState("");

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      const token = localStorage.getItem("token");
      await axios.post(
        `${DOCTOR_BASE}/diagnose`,
        {
          doctorId: 1,
          patientId: patient.patientId,
          appointmentId: patient.id,
          notes,
          prescription,
        },
        {
          headers: { Authorization: `Bearer ${token}` },
        }
      );
      setMessage("Diagnosis saved!");
      onClose();
    } catch (err) {
      console.error(err);
      setMessage("Error saving diagnosis");
    }
  };

  return (
    <div className="modal-backdrop">
      <div className="modal">
        <h3>Diagnose Patient {patient.patientId}</h3>
        <form onSubmit={handleSubmit}>
          <textarea
            placeholder="Notes"
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
          />
          <textarea
            placeholder="Prescription"
            value={prescription}
            onChange={(e) => setPrescription(e.target.value)}
          />
          <button type="submit">Submit</button>
          <button type="button" onClick={onClose}>
            Cancel
          </button>
        </form>
        <p>{message}</p>
      </div>
    </div>
  );
};

export default DiagnoseModal;
