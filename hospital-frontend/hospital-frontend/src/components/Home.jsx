import React from "react";
import { useNavigate } from "react-router-dom";

const Home = () => {
  const navigate = useNavigate();

  return (
    <div style={styles.container}>
      <h1>Welcome to Hospital Portal</h1>
      <p>Please login or register to continue</p>
      <div style={styles.buttonContainer}>
        <button style={styles.button} onClick={() => navigate("/login")}>
          Login
        </button>
        <button style={styles.button} onClick={() => navigate("/register")}>
          Register
        </button>
      </div>
    </div>
  );
};

const styles = {
  container: { textAlign: "center", marginTop: "50px" },
  buttonContainer: { marginTop: "20px" },
  button: { padding: "10px 20px", margin: "0 10px", cursor: "pointer" },
};

export default Home;
