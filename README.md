# MyAnime 🎬
![alt text](screenshots/image.png)

<div align="center">

<br/>

[![Flutter](https://img.shields.io/badge/Flutter-Framework-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-Language-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Dio](https://img.shields.io/badge/HTTP%20Client-Dio-E53945)](https://pub.dev/packages/dio)
[![GoRouter](https://img.shields.io/badge/Navigation-GoRouter-E53945)](https://pub.dev/packages/go_router)
[![SharedPreferences](https://img.shields.io/badge/Local%20Storage-SharedPreferences-FFC857)](https://pub.dev/packages/shared_preferences)
[![Kitsu API](https://img.shields.io/badge/API-Kitsu-E53945)](https://kitsu.docs.apiary.io/)

[▶ Watch App Demo](https://drive.google.com/file/d/1b10rZJe1bVYwjlsweOOT_E8GaZ1ZZn3w/view?usp=sharing)

</div>

### Anime Discovery & Personal Collection App

MyAnime is a Flutter application powered by the [Kitsu API](https://kitsu.docs.apiary.io/), designed to provide users with an engaging anime discovery experience.

Users can explore anime, search for titles, view detailed information, create personal accounts, and manage their own favourite collections.

The project extends the networking concepts introduced in Flutter Course – Section 7 into a more complete application with authentication, pagination, search, favourites, and structured navigation.

--- 

## Table of Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Technologies](#technologies)
- [API Integration](#api-integration)
- [Project Architecture](#project-architecture)
- [Project Structure](#project-structure)
- [Navigation Experiments – Part C](#navigation-experiments--part-c)
- [Error Handling](#error-handling)
- [Installation](#installation)
- [Build](#build)
- [Educational Notes](#educational-notes)

---

## Features

### 1. Authentication

- User registration and login.
- Local account storage using SharedPreferences.
- Support for multiple user accounts.
- Persistent login sessions.
- Username and password validation.
- Duplicate username detection.
- Protected navigation routes.

### 2. Anime Discovery

- Fetch anime information from Kitsu API.
- Display anime posters, titles, ratings, and episode counts.
- Paginated anime collection.
- Load more anime while scrolling.
- Pull-to-refresh functionality.
- Loading and error states.

### 3. Search

- Search anime by title using the Kitsu API.
- Display up to 5 search results per page.
- Paginated search results.
- Empty search results handling.
- Clear search and return to the anime collection.

### 4. Favourites

- Add and remove anime from favourites.
- Store favourite anime IDs locally.
- Maintain separate favourite collections for each user.
- Retrieve multiple favourite anime in a single API request.
- Display an empty state when no favourites exist.

### 5. Anime Details

- Dedicated anime details page.
- Display anime poster, title, and rating.
- Show episode count when available.
- Display anime descriptions.
- Add or remove anime from favourites.

### 6. Navigation

- Declarative routing using GoRouter.
- Separate routes for Home, Favourites, Login, and Anime Details.
- Navigation drawer.
- Authentication-based route redirection.

---

## Screenshots

Application screenshots will be added to the `screenshots/` directory.

|                 Login                |                   Home                   |
| :----------------------------------: | :------------------------------------------: |
| ![Home Screen](screenshots\Login.jpg) | ![Discover Screen](screenshots/Home.jpg) |

|               Search             |                  Anime Details                  |
| :----------------------------------------: | :----------------------------------------: |
| ![Details Screen](screenshots/Search.jpg) | ![My List Screen](screenshots/Details.jpg) |

|               Favourites            |                  Sidebar                 |
| :----------------------------------------: | :----------------------------------------: |
| ![Details Screen](screenshots/Favourites.jpg) | ![My List Screen](screenshots/Sidebar.jpg) |

---

## Technologies

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Application programming language |
| Dio | HTTP networking and API requests |
| GoRouter | Application navigation and routing |
| SharedPreferences | Local account and favourites storage |
| Kitsu API | Anime data provider |

### Development Environment

- Flutter: 3.35.3
- Dart SDK: 3.9.2
- Dio: ^5.11.1
- GoRouter: ^17.2.3
- SharedPreferences: ^2.5.5

---

## API Integration

MyAnime uses the Kitsu API to retrieve anime information.

**Base URL:**

`https://kitsu.app/api/edge/`

### Networking Implementation

The application uses Dio with centralized configuration through `ApiClient`.

The configuration includes:

- Base URL.
- Connection timeout.
- Receive timeout.
- Send timeout.
- JSON:API request headers.

### JSON:API Format

Kitsu follows the JSON:API specification.

Anime information is retrieved from the nested `data` and `attributes` objects and converted into Dart model objects.

### Field Filtering

The application requests only the anime attributes required by the interface using `fields[anime]`.

This reduces unnecessary response data and improves network efficiency.

### Pagination

- 20 anime per regular page.
- 5 anime per search page.
- Pagination follows the API-provided `links.next`.
- Duplicate anime entries are prevented.
- Additional requests are controlled to avoid overlapping requests.

---

## Project Architecture

The project follows a layered structure to separate responsibilities.

```mermaid
flowchart TD
    UI[Pages and Widgets]
    Controller[Anime Controller]
    Service[Anime Service]
    Client[API Client]
    API[Kitsu API]
    Model[Anime Model]
    Auth[Authentication Service]
    Fav[Favourites Service]
    Storage[(SharedPreferences)]

    UI --> Controller
    Controller --> Service
    Service --> Client
    Client --> API
    API --> Service
    Service --> Model
    UI --> Auth
    UI --> Fav
    Auth --> Storage
    Fav --> Storage
```

### Main Layers

**Models**
- Convert API JSON responses into structured Dart objects.
- Handle missing and nullable anime attributes.

**Services**
- Handle API communication.
- Manage authentication and local storage.
- Manage user-specific favourites.

**Controllers**
- Manage anime data and application state.
- Handle search, pagination, loading, and refreshing.
- Notify listeners when application data changes.

**Pages**
- Provide the main application screens.

**Widgets**
- Provide reusable UI components.

---

## Project Structure

```text
lib/
├── controllers/
│   └── anime_controller.dart
│
├── exceptions/
│   └── api_exception.dart
│
├── models/
│   ├── anime.dart
│   └── user_account.dart
│
├── pages/
│   ├── anime_details_page.dart
│   ├── fav_page.dart
│   ├── home_page.dart
│   └── login_page.dart
│
├── services/
│   ├── anime_service.dart
│   ├── api_client.dart
│   ├── auth_service.dart
│   └── favourites_service.dart
│
├── utils/
│   └── app_constants.dart
│
├── widgets/
│   ├── anime_card.dart
│   ├── anime_grid.dart
│   ├── app_drawer.dart
│   ├── error_widget.dart
│   ├── loading_widget.dart
│   └── search_field.dart
│
├── main.dart
└── router.dart
```

---

## Navigation Experiments – Part C

### 1. GoRouter Routes

Home and Favourites are implemented using individual `GoRoute` routes rather than `ShellRoute`.

### 2. context.go() vs context.push() and context.pop()

The navigation methods were tested to understand their effects on the navigation stack and widget lifecycle.

| Method | Behavior |
|---|---|
| `context.go()` | Navigates directly to the specified route. |
| `context.push()` | Adds a new route on top of the current route. |
| `context.pop()` | Removes the current route and returns to the previous route. |

### 3. initState() Experiment

The following debug message was added to HomePage:

```dart
debugPrint('Home: initState');
```

The experiment demonstrated that returning to an existing HomePage through `push()` and `pop()` does not necessarily execute `initState()` again.

This happens because the previous page remains in the navigation stack.

### 4. Manual UI Updates

When a page remains in the navigation stack, its `initState()` is not automatically called again.

Possible approaches to update the interface include:

- **setState():** Rebuilds the widget after local state changes.
- **Callback:** Allows a child page to notify its previous page when an operation is completed.
- **Reload:** Calls a data-loading method when returning to the previous page.

The project uses `setState()` for local UI updates and `ChangeNotifier` through AnimeController for managing and notifying changes in anime data.

### 5. Scalability to 10 Screens

Using manual callbacks and reload methods across ten screens can become complicated and difficult to maintain.

It requires managing multiple callbacks, passing functions between screens, and avoiding unnecessary API requests.

A centralized state management solution would be more suitable for a larger application because multiple screens can share and update application data without manually connecting every screen.

---

## Error Handling

The application includes handling for:

- Network connection failures.
- Request timeouts.
- API response errors.
- Missing or nullable anime attributes.
- Image loading failures.
- Authentication validation errors.
- Empty search results.
- Pagination failures with retry support.
- Favourite update failures.

A custom `ApiException` class is used to provide meaningful error messages to the application interface.

---

## Installation

### Prerequisites

- Flutter SDK 3.35.3 or compatible version.
- Dart SDK 3.9.0 or newer within the supported SDK range.
- Android Studio or Visual Studio Code.

### 1. Clone the repository

```bash
git clone YOUR_REPOSITORY_URL
```

### 2. Navigate to the project directory

```bash
cd myanime_1
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Run the application

```bash
flutter run
```

### API Requirements

Kitsu API is publicly accessible for reading anime information and does not require an API key.

---

## Build

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK is located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Educational Notes

This project was developed as part of Flutter Course – Section 7.

The original educational repository introduces real API integration using Kitsu and covers concepts such as:

- Dio networking.
- JSON:API response structure.
- BaseOptions and HTTP headers.
- Dart models and JSON parsing.
- Custom API exceptions.
- Infinite scrolling and pagination.
- Widget lifecycle and mounted.
- Controller disposal.

The current project extends these concepts through authentication, search, user-specific favourites, anime details, and structured navigation.

**Original Course Repository:**

[Flutter Course – Section 7](https://github.com/Atef-Mousa/flutter-course-section-7)

**Related Section:**

[Flutter Course – Section 6](https://github.com/Atef-Mousa/flutter-course-section-6)

---

## License

This project was developed for educational purposes as part of a Flutter course assignment.

---

<div align="center">

### Your Anime World. Your Next Favorite Story.

*Discover new worlds. Find your next obsession.*

</div>