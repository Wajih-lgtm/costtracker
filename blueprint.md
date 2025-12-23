# Project Blueprint

## Overview

This document outlines the architecture and implementation of a Flutter application with offline-first capabilities. The application allows users to view and manage master data (Projects, Sites, WBS Items) and create incidents, even when the device is offline. The data is synchronized with a backend server when a network connection is available.

## Features

- **Offline First**: The application is designed to be fully functional without a network connection. Data is stored locally and synchronized with the backend when the connection is restored.
- **Master Data Management**: Users can view and search for master data, including projects, sites, and WBS items.
- **Incident Creation**: Users can create new incidents, which are stored locally and synchronized with the backend.
- **Authentication**: The application includes a basic authentication flow with login and logout functionality.
- **Role-Based Access Control**: The "Create Incident" feature is restricted to users with the "admin" role.
- **Synchronization Status**: A dedicated screen shows the status of the data synchronization process.

## Architecture

- **State Management**: The application uses `flutter_riverpod` for state management, providing a clear and scalable way to manage the application's state.
- **Routing**: Navigation is handled by the `go_router` package, which provides a declarative and type-safe routing solution.
- **Database**: The application uses a local `sqlite` database through the `drift` package to store data offline.
- **API Communication**: The `dio` package is used for making HTTP requests to the backend API.

## Implemented Style and Design

- **UI Components**: The application uses standard Material Design components, including `AppBar`, `Scaffold`, `ListView`, `DataTable`, and `TextField`.
- **Layout**: The layout is organized using `Column`, `Row`, and `Padding` widgets to create a clean and user-friendly interface.
- **Search and Filter**: The master data screens include a search bar to filter the data in the tables.
- **Reusable Widgets**: A reusable `MasterDataTable` widget has been created to display paginated and sortable data, reducing code duplication.

## Current Plan

- **Implement the `MasterDataTable` widget**: The `MasterDataTable` widget has been created and integrated into the `ProjectsScreen`, `SitesScreen`, and `WbsItemsScreen`.
- **Verify the build**: The application has been successfully built for Android, and all verification steps have been completed.
- **Final Testing**: The application is now ready for final testing on an Android device to ensure all functionalities are working as expected.
