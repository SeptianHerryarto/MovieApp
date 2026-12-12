# MovieApp – iOS Movie Discovery App

A movie discovery application built with **Swift and UIKit**, powered by [The Movie Database (TMDB) API](https://www.themoviedb.org/). This project was developed as part of an iOS Developer Technical Assessment.

## Features

- **Movie Genres** – Browse official movie genres from TMDB.
- **Discover Movies** – Explore movies based on the selected genre.
- **Movie Details** – View movie information, including title, overview, release date, runtime, rating, and images.
- **Movie Reviews** – Read user reviews and ratings.
- **Movie Trailers** – Watch available movie trailers through YouTube.
- **Pagination** – Load additional movies and reviews while scrolling.
- **Error Handling** – Display error messages and provide appropriate recovery actions.

## Tech Stack

- **Language:** Swift
- **UI Framework:** UIKit
- **Architecture:** VIPER
- **Networking:** URLSession with async/await
- **API:** TMDB API
- **JSON Parsing:** Codable / JSONDecoder
- **Image Loading:** URLSession
- **Navigation:** UINavigationController
- **Minimum iOS Version:** iOS 13+

## Architecture

The application follows the **VIPER architecture** to separate responsibilities and improve maintainability.

Each module is organized into five components:

| Component | Responsibility |
|---|---|
| View | Handles UI and user interactions. |
| Interactor | Handles business logic and data operations. |
| Presenter | Connects the View and Interactor. |
| Entity | Contains application data models. |
| Router | Handles navigation between modules. |

### Project Structure

```text
MovieApp/
├── MovieApp/
│   ├── App/
│   │   ├── AppDelegate.swift
│   │   └── SceneDelegate.swift
│   ├── Core/
│   │   ├── Constants/
│   │   ├── Network/
│   │   └── UI/
│   ├── Modules/
│   │   ├── Genre/
│   │   │   ├── Entity/
│   │   │   ├── Interactor/
│   │   │   ├── Presenter/
│   │   │   ├── Router/
│   │   │   └── View/
│   │   ├── MovieList/
│   │   │   ├── Entity/
│   │   │   ├── Interactor/
│   │   │   ├── Presenter/
│   │   │   ├── Router/
│   │   │   └── View/
│   │   └── MovieDetail/
│   │       ├── Entity/
│   │       ├── Interactor/
│   │       ├── Presenter/
│   │       ├── Router/
│   │       └── View/
│   └── Assets.xcassets/
└── MovieApp.xcodeproj/
```

## Requirements

Before running the application, make sure you have:

- macOS
- Xcode 14 or later
- iOS 13 or later simulator or device
- TMDB API Read Access Token

## Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/SeptianHerryarto/MovieApp.git
cd MovieApp
```

### 2. Configure TMDB API

This application uses TMDB API authentication through a Bearer Access Token.

1. Create an account at [The Movie Database](https://www.themoviedb.org/).
2. Generate an API Read Access Token from your TMDB account settings.
3. Configure the token in the application's `TMDBConfig.swift` according to the configuration expected by the project.

**Important:** Do not commit your personal API token or other sensitive credentials to a public repository.

### 3. Open the Project

Open `MovieApp.xcodeproj` using Xcode.

### 4. Build and Run

1. Select an iOS Simulator or connected device.
2. Select the `MovieApp` scheme.
3. Press `Cmd + R` to build and run the application.

## API Reference

This application uses the following TMDB API endpoints:

| Feature | Endpoint |
|---|---|
| Movie Genres | `/genre/movie/list` |
| Discover Movies | `/discover/movie` |
| Movie Details | `/movie/{movie_id}` |
| Movie Reviews | `/movie/{movie_id}/reviews` |
| Movie Videos | `/movie/{movie_id}/videos` |

API documentation: [TMDB API Documentation](https://developer.themoviedb.org/docs)

## Acknowledgements

- [The Movie Database (TMDB)](https://www.themoviedb.org/) for providing movie data and API services.

This product uses the TMDB API but is not endorsed or certified by TMDB.

---

**Developed by Septian Dwi Herryarto**  
iOS Developer
