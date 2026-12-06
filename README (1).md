# Find It -- University Lost and Found Application

Find It is a university Lost and Found mobile application built with
**Flutter and Dart**. It helps students report lost and found
belongings, browse reports, view item details, and submit claims to
recover found items.

The application uses a cloud-based architecture: the Flutter frontend
communicates with a backend API deployed on **Vercel**, while the
backend stores and retrieves data from a **MySQL database hosted on
Aiven**.

## Features

-   User registration and login
-   User authentication
-   Lost item reporting
-   Found item reporting
-   Browse lost and found reports
-   View item details
-   Submit claims for found belongings
-   Manage personal reports
-   User profile
-   Cloud database integration
-   Deployed backend API

## Technology Stack

  Layer                     Technology
  ------------------------- ----------------
  Mobile frontend           Flutter
  Frontend language         Dart
  Backend runtime           Node.js
  Backend framework         Express.js
  Backend language          TypeScript
  Backend hosting           Vercel
  Database                  MySQL
  Cloud database hosting    Aiven
  Database administration   DBeaver
  API testing               Postman
  Version control           Git and GitHub

## System Architecture

Find It follows a frontend--backend--database architecture.

``` text
+-------------------------+
| Flutter Mobile App      |
|          Dart           |
+------------+------------+
             |
             | HTTPS / REST API
             v
+-------------------------+
| Backend API             |
| Node.js + Express       |
| TypeScript              |
| Deployed on Vercel      |
+------------+------------+
             |
             | Database connection
             v
+-------------------------+
| MySQL Database          |
| Hosted on Aiven         |
+-------------------------+

DBeaver: Database administration
Postman: API testing
```

### Request Flow

1.  A student interacts with the Flutter application.
2.  Flutter sends an HTTP request to the backend API hosted on Vercel.
3.  The backend processes the request and performs the required
    application logic.
4.  The backend communicates with the MySQL database hosted on Aiven.
5.  The backend returns a response to the Flutter application.
6.  Flutter displays the result to the student.

## Repository Structure

The main project folders include:

``` text
find_it/
├── backend/        # Node.js, Express.js and TypeScript backend
├── lib/            # Flutter application source code
├── android/        # Android platform configuration
├── ios/            # iOS platform configuration, if included
├── test/           # Flutter tests, if included
├── pubspec.yaml    # Flutter dependencies and configuration
└── README.md       # Project documentation
```

The exact folder contents may vary as the project evolves.

## Requirements

-   Flutter SDK
-   Dart SDK (included with Flutter)
-   Android Studio or another supported IDE
-   Android emulator or a physical device
-   Node.js and npm (for backend development)
-   Git

## Getting Started

### 1. Clone the repository

``` bash
git clone https://github.com/braakh2005/Find-It.git
cd Find-It
```

### 2. Run the Flutter application

Install Flutter dependencies:

``` bash
flutter pub get
```

Start an Android emulator or connect a device, then run:

``` bash
flutter run
```

### 3. Backend development

The backend is deployed on Vercel. The Flutter application should use
the deployed API base URL.

To run the backend locally:

``` bash
cd backend
npm install
npm run dev
```

If the project defines a different package manager or development
script, follow the configuration in `backend/package.json`.

## Environment Configuration

The backend uses environment variables to connect securely to the Aiven
MySQL database.

Typical database configuration values:

``` env
DB_HOST=your_aiven_host
DB_PORT=your_aiven_port
DB_USER=your_database_user
DB_PASSWORD=your_database_password
DB_NAME=your_database_name
```

Configure these values in the appropriate local environment file for
development and in **Vercel Project Settings → Environment Variables**
for deployment.

**Security notes:**

-   Never commit `.env` files, database passwords, API secrets, or
    private certificates to GitHub.
-   Do not put database credentials in the Flutter application.
-   Use Vercel environment variables for deployed backend secrets.
-   Keep Aiven credentials and certificates private.

## Database

The project uses **MySQL hosted on Aiven** as its centralized cloud
database.

-   **Aiven** hosts the database.
-   **MySQL** stores application records.
-   **DBeaver** is used to connect to the database, run SQL queries, and
    inspect records.

The backend connects to Aiven. The Flutter application communicates with
the backend rather than connecting directly to MySQL.

## API Testing

Backend endpoints were tested using **Postman**.

Authentication routes implemented in the backend include:

  Method   Endpoint                      Purpose
  -------- ----------------------------- ---------------------------
  POST     `/api/auth/register`          Register a user
  POST     `/api/auth/login`             Log in a user
  POST     `/api/auth/forgot-password`   Request password recovery
  POST     `/api/auth/reset-password`    Reset a password

Other report and category routes are handled by the backend. Refer to
the backend source code for the current route definitions.

## Testing and Verification

The integrated application was tested to verify:

-   User registration through the Flutter application
-   User login and authentication
-   Requests reaching the backend deployed on Vercel
-   Backend connectivity to the Aiven MySQL database
-   Successful storage of registered user information
-   Operation of the application's implemented screens and features

## Deployment

-   **Frontend:** Flutter mobile application running on a supported
    device or emulator.
-   **Backend:** Deployed on Vercel.
-   **Database:** Hosted on Aiven Cloud MySQL.

The Flutter application's API base URL must point to the correct
deployed Vercel backend environment.

## Tools Used

-   **DBeaver:** Database administration and SQL query management.
-   **Postman:** Backend API request and response testing.
-   **Git:** Source code version control.
-   **GitHub:** Remote repository hosting.

## Project Goal

The goal of Find It is to make it easier for university students to
report, search for, and recover lost belongings through one organized
digital platform.

## Project Information

-   **Project:** Find It -- University Lost and Found Application
-   **Frontend:** Flutter and Dart
-   **Backend:** Node.js, Express.js, TypeScript
-   **Backend Hosting:** Vercel
-   **Database:** Aiven Cloud MySQL
-   **Database Tool:** DBeaver
-   **API Testing:** Postman
-   **Repository:** [Find-It on
    GitHub](https://github.com/braakh2005/Find-It)
-   **Status:** Completed and tested

------------------------------------------------------------------------

**Note:** Keep deployment URLs, environment variables, and credentials
updated privately as the project configuration changes. Never publish
passwords, private keys, or database certificates in this README.
