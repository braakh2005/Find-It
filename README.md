# Find It – University Lost and Found Application

## Project Description

Find It is a University Lost and Found Application developed using Flutter and Dart. The application helps university students report lost and found items, browse available reports, view item details, and submit claims for found belongings.

The project uses a cloud-hosted database and a backend API to manage communication between the Flutter application and the database.

## Database

The project uses a **Global Cloud Database hosted on Aiven** instead of a local MySQL database.

- **Aiven:** Cloud database hosting and management.
- **DBeaver:** Database connection, administration, and query management.
- **MySQL:** Database management system.

The cloud database allows the application backend to connect to a centralized database rather than relying on a local XAMPP environment.

## Backend API

A local backend API was developed to connect the Flutter application with the global database.

The API handles communication between the frontend and database, including user authentication, reports, categories, and other application operations.

### API Testing

The API endpoints were tested using **Postman** to verify that requests and responses work correctly before integrating them with the Flutter application.

## Technologies Used

- **Flutter** – Cross-platform application development.
- **Dart** – Frontend programming language.
- **MySQL** – Database management system.
- **Aiven** – Global cloud database hosting.
- **DBeaver** – Database management and administration.
- **Backend API** – Communication between the application and database.
- **Postman** – API testing and verification.

## Main Features

- User Login and Signup.
- User Authentication.
- Report Lost Items.
- Report Found Items.
- Browse Lost and Found Reports.
- View Item Details.
- Claim Found Items.
- Manage Reports.
- Cloud Database Integration.
- Backend API Integration.

## Project Architecture

The application follows a frontend-backend-database architecture:

1. **Frontend:** Flutter and Dart provide the user interface.
2. **Backend:** The API processes requests from the Flutter application.
3. **Database:** Aiven hosts the global MySQL database.
4. **Database Management:** DBeaver is used to manage and inspect the database.
5. **API Testing:** Postman is used to test API endpoints and responses.

## Development and Testing Workflow

1. Developed the Flutter application.
2. Created and configured the MySQL database on Aiven.
3. Connected to the cloud database using DBeaver.
4. Developed the local backend API.
5. Tested API endpoints using Postman.
6. Integrated the API with the Flutter application.

## Project Goal

The main goal of Find It is to provide a simple and efficient digital platform for university students to report, search for, and recover lost belongings.

---

**Project:** Find It – University Lost and Found Application  
**Database:** Aiven Cloud MySQL  
**Database Tool:** DBeaver  
**API Testing Tool:** Postman  
**Frontend:** Flutter & Dart
