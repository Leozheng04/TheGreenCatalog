//
//  exploreView.swift
//  TheGreenCatalog
//
//  Created by Leo Zheng on 10/29/26.
//

import SwiftUI
import Foundation

struct exploreView: View {
    
//    The schema
    struct PlantIndex: Codable, Identifiable {
        let id: String
        let slug: String?
        let scientificName: String?
        let difficulty: String?
        
        var displayName: String? {
            slug?.replacingOccurrences(of: "-", with: " ").capitalized ?? "Unknown"
        }
    }
    
    struct PlantInfo: Decodable {
        struct Taxonomy: Decodable {
            let sciName: String?
        }

        struct Care: Decodable {
            let watering: String?
            let placement: String?
        }

        struct Lighting: Decodable {
            let description: String?
            let sunlightHours: String?
        }

        let featuredImage: String?
        let metaDescription: String?
        let taxonomy: Taxonomy?
        let care: Care?
        let lighting: Lighting?
        let canonicalUrl: URL?

        var imageURL: URL? {
            let siteURL = URL(string: "https://www.plantsolve.com")
            return featuredImage.flatMap { URL(string: $0, relativeTo: siteURL)?.absoluteURL }
        }

        var sunlight: String? {
            lighting?.description ?? lighting?.sunlightHours ?? care?.placement
        }

        static func load(from url: URL) async throws -> Self {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let response = response as? HTTPURLResponse,
                  (200..<300).contains(response.statusCode) else {
                throw URLError(.badServerResponse)
            }
            return try JSONDecoder().decode(Self.self, from: data)
        }
    }

    @State private var plantIndexes: [PlantIndex] = []
    @State private var featuredPlants: [PlantIndex] = []
    @State private var plantInfoByID: [String: PlantInfo] = [:]
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""
    
    fileprivate static let plantSolveBaseURL = "https://www.plantsolve.com/api/v1/plants"
    
    private var searchResults: [PlantIndex] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !query.isEmpty else { return [] }

        return plantIndexes.filter { plant in
            let name = plant.displayName ?? ""
            let scientificName = plant.scientificName ?? ""

            return name.localizedCaseInsensitiveContains(query)
                || scientificName.localizedCaseInsensitiveContains(query)
        }
    }
    
    
    
    @MainActor
    private func getPlantData() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        guard let indexURL = URL(
            string: "\(Self.plantSolveBaseURL)/index.json"
        ) else {
            errorMessage = "Invalid URL"
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: indexURL)

            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode) else {
                throw URLError(.badServerResponse)
            }

            let indexes = try JSONDecoder().decode([PlantIndex].self, from: data)
            plantIndexes = indexes

            let featured = Array(indexes.prefix(3))
            featuredPlants = featured

            for plant in indexes {
                if Task.isCancelled { break }
                guard plantInfoByID[plant.id] == nil,
                      let slug = plant.slug,
                      let detailURL = URL(string: "\(Self.plantSolveBaseURL)/\(slug).json") else {
                    continue
                }

                if let info = try? await PlantInfo.load(from: detailURL) {
                    plantInfoByID[plant.id] = info
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !searchText.isEmpty {
                        Text("Search Results")
                            .font(.title2)
                            .bold()

                        if searchResults.isEmpty {
                            Text("No plants found")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(searchResults) { plant in
                                PlantCard(plant: plant, cachedInfo: plantInfoByID[plant.id])
                            }
                        }
                    }
                    Text("Featured Plants")
                        .font(.title2)
                        .bold()

                    ForEach(featuredPlants) { plant in
                        PlantCard(plant: plant, cachedInfo: plantInfoByID[plant.id])
                    }
                }
                .padding()
            }
            .navigationTitle("Explore Plants")
            .searchable(text: $searchText, prompt: "Search plants")
            .logoImage()
            .task {
                await getPlantData()
            }
        }
    }
}

private struct SavedPlant: Codable, Identifiable {
    let plant: exploreView.PlantIndex
    var imageURL: URL?

    var id: String { plant.id }
}

private struct PlantFavorites: DynamicProperty {
    @AppStorage("favoritePlants") private var data = Data()

    var plants: [SavedPlant] {
        get { (try? JSONDecoder().decode([SavedPlant].self, from: data)) ?? [] }
        nonmutating set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                data = encoded
            }
        }
    }
}

struct FavoritesView: View {
    private var favorites = PlantFavorites()

    var body: some View {
        NavigationStack {
            Group {
                if favorites.plants.isEmpty {
                    ContentUnavailableView(
                        "No favorites yet",
                        systemImage: "heart",
                        description: Text("Tap the heart on a plant’s detail page to save it here.")
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(favorites.plants) { favorite in
                                PlantCard(plant: favorite.plant, savedImageURL: favorite.imageURL)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Favorites")
            .logoImage()
        }
    }
}

private struct PlantCard: View {
    let plant: exploreView.PlantIndex
    var cachedInfo: exploreView.PlantInfo? = nil
    var savedImageURL: URL? = nil

    var body: some View {
        NavigationLink {
            PlantDetailView(plant: plant, cachedInfo: cachedInfo)
        } label: {
            HStack(spacing: 18){
                if let imageURL = cachedInfo?.imageURL ?? savedImageURL {
                    AsyncImage(url: imageURL) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        } else if phase.error != nil {
                            Image(systemName: "leaf")
                                .foregroundStyle(.green)
                        } else {
                            ProgressView()
                        }
                    }
                } else {
                    Image(systemName: "leaf")
                        .foregroundStyle(.green)
                }
                VStack{
                    Text("Name")
                        .bold()
                    Text(plant.displayName ?? "Unknown")
                        .font(.subheadline)
                }
                    .frame(
                        maxWidth: .infinity,
                        minHeight: 70,
                        maxHeight: 70,
                        alignment: .topLeading
                    )
                VStack{
                    Text("Difficulty")
                        .bold()
                    Text(plant.difficulty ?? "Unknown")
                        .font(.subheadline)
                }
                    .frame(
                        maxWidth: .infinity,
                        minHeight: 70,
                        maxHeight: 70,
                        alignment: .topLeading
                    )
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .padding()
            .contentShape(Rectangle())
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .frame(maxWidth: .infinity)
            .background(.green.opacity(0.07))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.green.opacity(0.3), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct PlantDetailView: View {
    let plant: exploreView.PlantIndex
    let cachedInfo: exploreView.PlantInfo?
    private var favorites = PlantFavorites()

    init(plant: exploreView.PlantIndex, cachedInfo: exploreView.PlantInfo?) {
        self.plant = plant
        self.cachedInfo = cachedInfo
    }

    private var isFavorite: Bool {
        favorites.plants.contains { $0.id == plant.id }
    }

    private func toggleFavorite() {
        var plants = favorites.plants
        if let index = plants.firstIndex(where: { $0.id == plant.id }) {
            plants.remove(at: index)
        } else {
            plants.append(SavedPlant(plant: plant, imageURL: plantInfo?.imageURL))
        }
        favorites.plants = plants
    }

    @State private var loadedInfo: exploreView.PlantInfo?
    @State private var isLoading = true
    @State private var errorMessage: String?

    private var plantInfo: exploreView.PlantInfo? {
        loadedInfo ?? cachedInfo
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let imageURL = plantInfo?.imageURL {
                    AsyncImage(url: imageURL) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 240)
                                .clipped()
                        } else if phase.error != nil {
                            imagePlaceholder
                        } else {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .frame(height: 240)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(plant.displayName ?? "Unknown")
                        .font(.largeTitle.bold())
                    Text(plantInfo?.taxonomy?.sciName ?? plant.scientificName ?? "Scientific name unavailable")
                        .font(.subheadline.italic())
                        .foregroundStyle(.secondary)
                }

                if let plantInfo {
                    detailSection(title: "Description", text: plantInfo.metaDescription)
                    detailSection(title: "Watering", text: plantInfo.care?.watering)
                    detailSection(title: "Sunlight", text: plantInfo.sunlight)

                    if let url = plantInfo.canonicalUrl {
                        Link("Plant care data from PlantSolve", destination: url)
                            .font(.footnote)
                    }
                } else if isLoading {
                    ProgressView("Loading plant information…")
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else if let errorMessage {
                    ContentUnavailableView {
                        Label("Couldn’t load plant information", systemImage: "leaf")
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("Try Again") {
                            Task { await loadPlantInfo() }
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(plant.displayName ?? "Plant")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: toggleFavorite) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(.red)
                }
                .accessibilityLabel(isFavorite ? "Remove from Favorites" : "Add to Favorites")
            }
        }
        .task {
            await loadPlantInfo()
        }
    }

    private var imagePlaceholder: some View {
        Image(systemName: "leaf")
            .font(.largeTitle)
            .foregroundStyle(.green)
            .frame(maxWidth: .infinity)
            .frame(height: 240)
            .background(.green.opacity(0.08))
    }

    private func detailSection(title: String, text: String?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title3.bold())
            Text(text ?? "Information unavailable.")
                .font(.body)
                .foregroundStyle(text == nil ? .secondary : .primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @MainActor
    private func loadPlantInfo() async {
        guard plantInfo == nil else { return }

        guard let slug = plant.slug,
              let url = URL(string: "\(exploreView.plantSolveBaseURL)/\(slug).json") else {
            errorMessage = "This plant does not have a valid API address."
            isLoading = false
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let info = try await exploreView.PlantInfo.load(from: url)
            loadedInfo = info

            var plants = favorites.plants
            if let index = plants.firstIndex(where: { $0.id == plant.id }),
               let imageURL = info.imageURL,
               plants[index].imageURL != imageURL {
                plants[index].imageURL = imageURL
                favorites.plants = plants
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    exploreView()
}

