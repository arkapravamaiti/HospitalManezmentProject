// Centralized API base URLs. Default to relative paths so when the app is
// served from nginx at http://localhost it will proxy /api/* to backends.
// Builders or CI can still set REACT_APP_* to override if needed.
const AUTH_BASE = process.env.REACT_APP_API_URL || '/api';
const ADMIN_BASE = process.env.REACT_APP_ADMIN_URL || '/api/admin';
const DOCTOR_BASE = process.env.REACT_APP_DOCTOR_URL || '/api/doctor';
const PATIENT_BASE = process.env.REACT_APP_PATIENT_URL || '/api/patient';

export { AUTH_BASE, ADMIN_BASE, DOCTOR_BASE, PATIENT_BASE };
