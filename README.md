<div align="center">

# 🎬 MovieCatalog

### A native iOS app for browsing, searching and discovering movies — powered by the TMDb API.

<br/>

[![Swift](https://img.shields.io/badge/Swift-FA7343?style=for-the-badge&logo=swift&logoColor=white)](https://swift.org)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-0080FF?style=for-the-badge&logo=swift&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![TMDb](https://img.shields.io/badge/TMDb_API-01D277?style=for-the-badge&logo=themoviedatabase&logoColor=white)](https://developer.themoviedb.org)
[![iOS](https://img.shields.io/badge/iOS_17+-000000?style=for-the-badge&logo=apple&logoColor=white)](https://developer.apple.com/ios/)

</div>

---

## About

**MovieCatalog** is a native iOS app built in SwiftUI that consumes the [TMDb (The Movie Database)](https://www.themoviedb.org) public API. It lets users browse movies by category, search by title, apply filters, and dive into detailed information about any film (including cast and crew).

The project was built with no external dependencies, relying only on Swift Concurrency (`async/await`), `URLSession`, and SwiftUI's native tools.

---

## Screenshots

<div align="center"> 
<img width="800" height="530" alt="app" src="https://github.com/user-attachments/assets/51834822-0870-4108-8360-493130eee1da"/>
</div>

---

## Features

**Movie List**
- Pull-to-refresh and infinite scroll pagination
- Search by title with 500ms debounce

**Filters**
- Sort by popularity
- Release year range slider
- Multi-select genre chips
- Original language picker
- Active filter badge indicator with one-tap reset

**Movie Detail**
- Tagline, genres and star rating
- Synopsis
- Complete info: original title, release date, director, runtime, status and languages
- Horizontal cast scroll with profile photos
  
---

## Architecture

MVVM with Swift Concurrency

```
ContentView
    └── MovieListViewModel (@Observable)
            ├── TMDbService (singleton)
            │       └── URLSession + Bearer token auth
            └── SearchFilters (value type)

NavigationLink → MovieDetailsView
    └── MovieDetailViewModel (@Observable)
            └── TMDbService
```

## Tech Stack

| Layer | Technology |
|---|---|
| UI | SwiftUI |
| State management | `@Observable` macro (Swift 5.9) |
| Concurrency | Swift Concurrency — `async/await`, `Task`, `@MainActor` |
| Networking | `URLSession` — Bearer token (TMDb v4) |
| Image loading | Custom `AsyncImage`-style component |
| Data | TMDb REST API v3/v4 |
| Minimum target | iOS 17.0 |

---

## Getting Started

### 1. Get a TMDb API token

1. Create a free account at [themoviedb.org](https://www.themoviedb.org)
2. Go to **Settings → API → Create API Key**
3. Copy the **API Read Access Token (v4 auth)** — the long `eyJ…` string

### 2. Add the token to the project

Open `MovieCatalog/TMDB.swift` and paste your token:

```swift
enum TMDbConfig {
    static let apiKey = "your_token_here"
    // ...
}
```

### 3. Run

```bash
open MovieCatalog.xcodeproj
```

Hit **⌘R** in Xcode. Requires **Xcode 15.4+** and **iOS 17.0+**.

---

## Author

<div align="center">

<table>
  <tr>
    <td align="center">
      <a href="https://github.com/dayoleal"><img src="https://github.com/dayoleal.png" width="80" alt="Dayô Araújo" style="border-radius:50%"/></a>
      <br/><sub><b>Dayô Araújo</b></sub><br/>
      <a href="https://github.com/dayoleal"><img src="https://skillicons.dev/icons?i=github" alt="GitHub"/></a>
      <a href="https://www.linkedin.com/in/dayo-araujo/"><img src="https://skillicons.dev/icons?i=linkedin" alt="LinkedIn"/></a>
    </td>
  </tr>
</table>

<sub>iOS Developer · Apple Developer Academy | Mackenzie</sub>

</div>

---

<div align="center">
<br/>
<sub>Built with Swift.</sub>
</div>
