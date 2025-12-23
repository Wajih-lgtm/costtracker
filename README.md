# Flutter Core Packages Demo

This is a demo application showcasing the use of various Flutter core packages.

## Authentication Module

This application now includes an authentication module with mock login functionality. The authentication is based on JSON Web Tokens (JWT) and uses the `flutter_secure_storage` package to persist the token.

### Mock Login

The login is mocked in the `AuthService` class. You can use the following credentials to log in:

*   **Admin:**
    *   **Email:** `admin@example.com`
    *   **Password:** `admin`
*   **User:**
    *   **Email:** `user@example.com`
    *   **Password:** `user`

### Role-Based Access Control (RBAC)

The application implements role-based access control to restrict access to certain routes. The user's role is encoded in the JWT and is used to determine which routes the user can access.

*   **Admin:** The `admin` role has access to all routes, including the `/create-incident` route.
*   **User:** The `user` role has access to all routes except the `/create-incident` route. If a user with the `user` role tries to access the `/create-incident` route, they will be redirected to the home page.

### Screens

The authentication module includes the following screens:

*   **LoginScreen:** This screen allows users to log in to the application.
*   **LogoutScreen:** This screen allows users to log out of the application.
*   **SessionExpiredScreen:** This screen is displayed when the user's session has expired.