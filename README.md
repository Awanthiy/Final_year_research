# Digital Tea Leaf Collection Management System 🌱

A full-stack digital platform developed as a final-year research project to support the management of tea leaf collection records, farmers, collectors, and collection-related data.

## 📌 Project Overview

The **Digital Tea Leaf Collection Management System** was developed to digitize and streamline the process of recording and managing tea leaf collections.

The system consists of a mobile application for tea collectors and a web-based administration dashboard. It provides a centralized backend and database for managing collection records and related information.

## 🏗️ System Architecture

The project consists of three main components:

- **Collector Mobile Application** — Flutter
- **Administration Dashboard** — React
- **Backend & Database** — Node.js, REST API, MySQL

```text
                 ┌─────────────────────┐
                 │   React Admin       │
                 │     Dashboard       │
                 └──────────┬──────────┘
                            │
                            │ REST API
                            ▼
                 ┌─────────────────────┐
                 │    Node.js Backend  │
                 │      REST API       │
                 └──────────┬──────────┘
                            │
                            ▼
                 ┌─────────────────────┐
                 │      MySQL DB       │
                 │   Collection Data   │
                 └──────────▲──────────┘
                            │
                            │ REST API
                            │
                 ┌──────────┴──────────┐
                 │  Flutter Collector  │
                 │       App           │
                 └─────────────────────┘
```

## ✨ Key Features

- Farmer and collector management
- Collector authentication
- Tea leaf collection recording
- Collection history and record management
- Administration dashboard
- RESTful API architecture
- MySQL relational database
- Mobile and web interfaces
- Authentication and password recovery
- Multilingual password recovery support
- Data management and reporting functionality

## 🛠️ Technologies Used

### Frontend
- Flutter
- React.js
- JavaScript

### Backend
- Node.js
- REST APIs

### Database
- MySQL

### Development & Tools
- Git
- GitHub
- Figma

## 📊 Data Management

The system was designed around structured tea collection data, including information related to:

- Farmers
- Collectors
- Collection quantities
- Collection dates
- Payment calculations
- Deductions
- Collection history

The database architecture was designed to maintain relationships between farmers, collectors, and collection records while supporting future expansion of the system.

## 🔬 Research Context

This project was developed as part of my **BSc (Hons) Software Engineering final-year research project** at **NSBM Green University, Sri Lanka**.

The project provided practical experience in:

- Data-driven application development
- Database design
- REST API development
- Full-stack software engineering
- Data modelling
- Authentication
- Mobile and web application development

## 🎯 Future Improvements

Potential future improvements include:

- Machine-learning-based analysis of collection data
- Predictive analytics
- Data visualization and analytical dashboards
- Larger-scale dataset integration
- Automated data quality checks
- Advanced reporting and analytics

## 👩‍💻 Author

**Awanthi Yasodara Malawanage**

BSc (Hons) Software Engineering  
NSBM Green University, Sri Lanka

## 📄 Project Status

Academic / Research Project

The project was developed for academic research and demonstration purposes.
