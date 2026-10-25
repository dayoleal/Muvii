<div align="center">

<img src="https://github.com/user-attachments/assets/4f2557aa-6bf7-4d66-a54f-8888e26a90af" width="130" alt="Muvi app icon" style="border-radius: 28px;"/>

# 🎬 Muvii


### A native iOS app for browsing, searching and discovering movies — powered by the TMDb API.

<br/>

[![Swift](https://img.shields.io/badge/Swift-FA7343?style=for-the-badge&logo=swift&logoColor=white)](https://swift.org)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-0080FF?style=for-the-badge&logo=swift&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![TMDb](https://img.shields.io/badge/TMDb_API-01D277?style=for-the-badge&logo=themoviedatabase&logoColor=white)](https://developer.themoviedb.org)
[![iOS](https://img.shields.io/badge/iOS_17+-000000?style=for-the-badge&logo=apple&logoColor=white)](https://developer.apple.com/ios/)

</div>

---

## About

**Muvii** is a native iOS app built in SwiftUI that consumes the [TMDb (The Movie Database)](https://www.themoviedb.org) public API. It lets users browse movies by category, search by title, apply filters, and dive into detailed information about any film (including cast and crew).

The project was built with no external dependencies, relying only on Swift Concurrency (`async/await`), `URLSession`, and SwiftUI's native tools.

---

## Screenshots

<div align="center"> 
<img width="1417" height="874" alt="Frame 93" src="https://github.com/user-attachments/assets/6b75cf05-8178-4e17-9ae1-ab8ecf815988" /></div>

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
            ├── TMDbService (injectable URLSession + token)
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
| Networking | `URLSession` — Bearer token (TMDb v4), kept out of git in `Secrets.plist` |
| Image loading | Custom `AsyncImage`-style component |
| Data | TMDb REST API v3/v4 |
| Minimum target | iOS 26.2 |

---

## Getting Started

### 1. Get a TMDb API token

1. Create a free account at [themoviedb.org](https://www.themoviedb.org)
2. Go to **Settings → API → Create API Key**
3. Copy the **API Read Access Token (v4 auth)** — the long `eyJ…` string

### 2. Add the token to the project

The token is **never** stored in the source code. The app reads it from `Secrets.plist`, a file that is listed in
`.gitignore`, so it stays on your machine.

```bash
cd MovieCatalog/MovieCatalog/Config
cp Secrets.example.plist Secrets.plist
```

Then open `Secrets.plist` in Xcode and paste your token as the value of `TMDB_ACCESS_TOKEN`.
(For CI you can set a `TMDB_ACCESS_TOKEN` environment variable instead.)

If the file is missing the app still launches and shows a "Chave da API do TMDb não configurada" error.

> A token that ships inside an app can be extracted by anyone who downloads it. Use a read-only token (as above) and,
> for a published app, put your own server between the app and TMDb.

### 3. Run

```bash
open MovieCatalog/MovieCatalog.xcodeproj
```

Hit **⌘R** in Xcode. Requires **Xcode 26** and **iOS 26.2**.

---

## Tests

Hit **⌘U** in Xcode to run everything. No token and no network are needed.

| Target | Framework | What it covers |
|---|---|---|
| `MovieCatalogTests` | Swift Testing | `TMDbService` requests and errors (with a stubbed `URLProtocol`), JSON decoding, `Secrets`, list/detail view models, filters, the diary (`LibraryStore`) and review editor |
| `MovieCatalogUITests` | XCTest / XCUITest | Browsing categories, searching, opening a movie, favoriting, watching, writing/editing/deleting a review and the diary screen |

UI tests launch the app with the `UI_TESTING` argument: the diary is kept in memory and, in debug builds, the network
is answered by fixtures in `MovieCatalog/Support/UITestingSupport.swift`.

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
