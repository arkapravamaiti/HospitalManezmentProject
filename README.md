# Hospital Management System

This is a comprehensive Hospital Management System built with a microservices architecture. The system provides functionalities for administrators, doctors, and patients, including user authentication, appointment booking, patient history management, and more.

## Table of Contents

- [Features](#features)
- [Architecture](#architecture)
- [Technologies Used](#technologies-used)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
  - [1. Environment Configuration](#1-environment-configuration)
  - [2. Running with Docker Compose](#2-running-with-docker-compose)
  - [3. Deploying to Kubernetes (Local)](#3-deploying-to-kubernetes-local)
- [Available Scripts](#available-scripts)
- [API Endpoints](#api-endpoints)

## Features

- **User Authentication**: Secure registration and login for all user roles (Admin, Doctor, Patient).
- **Admin Dashboard**: Manage doctors and view system-wide statistics.
- **Doctor Dashboard**: View appointments and diagnose patients.
- **Patient Dashboard**: Book appointments with available doctors and view personal medical history.
- **Appointment Management**: End-to-end appointment booking and tracking.
- **Medical History**: Securely stored and accessible patient diagnostic history.

## Architecture

The application is designed using a microservices architecture to ensure scalability, flexibility, and separation of concerns.

- **`auth-service`**: Handles user registration, login, and token generation.
- **`admin-service`**: Manages administrative tasks and data.
- **`doctor-service`**: Contains logic related to doctor-specific functionalities.
- **`patient-service`**: Manages patient data, appointments, and medical records.
- **`hospital-frontend`**: A React-based single-page application that serves as the user interface.
- **`postgres`**: A central PostgreSQL database used by all backend services.
- **`nginx`**: Acts as a reverse proxy in production (both for Docker Compose and Kubernetes) to route API requests to the appropriate microservice.

## Technologies Used

- **Backend**: Java 17, Spring Boot
- **Frontend**: React.js
- **Database**: PostgreSQL
- **Containerization**: Docker, Docker Compose
- **Orchestration**: Kubernetes
- **Build Tool**: Maven

## Prerequisites

Before you begin, ensure you have the following installed on your system:
- **Docker Desktop**: With Kubernetes enabled.
- **kubectl**: The Kubernetes command-line tool.
- **Java 17 (or higher)**: To build the backend services.
- **Node.js & npm**: To build the frontend application.
- **Maven**: To build the Java projects.

## Project Structure

```
.
├── HospitalMgmt/         # Backend microservices source code
│   ├── admin-service/
│   ├── auth-service/
│   ├── doctor-service/
│   └── patient-service/
├── hospital-frontend/    # Frontend React application source code
├── k8s/                  # Kubernetes manifests and deployment scripts
├── .gitignore
├── docker-compose.yml    # Main Docker Compose file for local development
├── pom.xml               # Parent POM for all backend services
└── README.md
```

## Getting Started

### 1. Environment Configuration

The system uses environment variables for configuration. The primary backend configuration is in `post.env`. For Kubernetes, configurations are managed via `k8s/configmap-secret.yaml`.

Ensure the database credentials in `post.env` match those in `docker-compose.yml`.

### 2. Running with Docker Compose

This is the simplest way to get the entire system running on your local machine.

**Step 1: Build the Java Applications**
Navigate to the `HospitalMgmt` directory and run the Maven build command.
```powershell
cd HospitalMgmt
mvn clean install
```

**Step 2: Build and Run the Docker Containers**
From the project root directory, run the following command:
```powershell
docker compose up --build
```
This command will:
1. Build Docker images for all the microservices and the frontend.
2. Start all the services defined in `docker-compose.yml`.

The application will be accessible at `http://localhost:80`.

### 3. Deploying to Kubernetes (Local)

The `k8s` directory contains all the necessary files to deploy the application to a Kubernetes cluster.

**Step 1: Ensure Local Images are Built**
The Kubernetes deployment is configured with `imagePullPolicy: Never`, which means it will use local Docker images. Make sure you have up-to-date images by running:
```powershell
docker compose build
```

**Step 2: Run the Local Deployment Script**
Execute the PowerShell script to deploy all resources to your local Kubernetes cluster.
```powershell
cd k8s
./deploy-local.ps1
```
This script will:
1. Create the `hospital-ns` namespace.
2. Apply all the manifests for services, deployments, ConfigMaps, secrets, and storage.
3. Set up Ingress for routing.

After deployment, you may need to configure your local `/etc/hosts` file to access the application via the Ingress host (`hospital.local`).

## Available Scripts

The project includes several PowerShell scripts to automate common tasks:

- **`run-docker-system.ps1`**: A wrapper script to start the system using Docker Compose.
- **`k8s/setup-prerequisites.ps1`**: Checks for and provides instructions to install `docker` and `kubectl`.
- **`k8s/setup-check.ps1`**: Verifies that the local environment is ready for Kubernetes deployment.
- **`k8s/deploy-local.ps1`**: Deploys the entire application stack to a local Kubernetes cluster.
- **`k8s/deploy.ps1`**: A more general deployment script intended for a configured remote cluster.

## API Endpoints

The frontend application proxies API requests through Nginx. The base paths are:
- **Authentication**: `/api/auth/**`
- **Admin**: `/api/admin/**`
- **Doctor**: `/api/doctor/**`
- **Patient**: `/api/patient/**`

Refer to the `nginx.conf` file in the `hospital-frontend` directory and the `k8s/ingress.yaml` file for detailed routing rules.
