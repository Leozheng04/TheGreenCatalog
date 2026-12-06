# The Green Catalog

The Green Catalog is a SwiftUI iOS app for discovering plants and learning how to care for them. Browse featured plants, look up watering and sunlight needs, and save plants you want to revisit.

## Features

- **Home** includes a beginner’s guide to choosing the right light and watering plants.
- **Explore** shows featured plants and lets you search by display name or scientific name. Plant cards show care difficulty.
- **Plant details** show a photo, scientific name, description, and watering and sunlight guidance when available.
- **Favorites** saves plants on your device. Tap the heart on a plant’s detail page to add or remove it.
- **Settings** lets you follow the system appearance or choose Light or Dark mode.

## Screenshots

| Home | Explore | Favorites | Plant details |
| --- | --- | --- | --- |
| <img src="screenshots/Screenshot%202026-12-06%20at%204.33.14%E2%80%AFPM.png" alt="Home tab showing the beginner plant care guide" width="230"> | <img src="screenshots/Screenshot%202026-12-06%20at%204.33.34%E2%80%AFPM.png" alt="Explore tab showing the search field and featured plants" width="230"> | <img src="screenshots/Screenshot%202026-12-06%20at%204.33.47%E2%80%AFPM.png" alt="Favorites tab showing two saved plants" width="230"> | <img src="screenshots/Screenshot%202026-12-06%20at%204.34.02%E2%80%AFPM.png" alt="Aglaonema Red Siam detail page with watering and sunlight guidance" width="230"> |

<details>
<summary>Xcode workspace and SwiftUI preview</summary>

<img src="screenshots/Screenshot%202026-12-06%20at%204.32.39%E2%80%AFPM.png" alt="Xcode showing ContentView.swift beside the Home preview on an iPhone 16 Pro" width="900">

</details>

## Run locally

1. Open `TheGreenCatalog.xcodeproj` in Xcode with support for iOS 18.2 or later.
2. Select the `TheGreenCatalog` scheme and an iPhone simulator running iOS 18.2 or later.
3. Press **⌘R** to build and run the app.

The plant catalog, care details, and plant photos load from the PlantSolve API and require an internet connection.
