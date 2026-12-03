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
    struct PlantIndex: Decodable, Identifiable {
        let id: String
        let slug: String?
        let scientificName: String?
        let difficulty: String?
        
        var displayName: String? {
            slug?.replacingOccurrences(of: "-", with: " ").capitalized ?? "Unknown"
        }
    }
    
    struct PlantInfo: Decodable {
        let featuredImage: String?
    }
    
    @State private var plantIndexes: [PlantIndex] = []
    @State private var featuredPlants: [PlantIndex] = []
    @State private var featuredImageURLs: [String: URL] = [:]
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""
    
    let plantSolveBaseURL = "https://www.plantsolve.com/api/v1/plants"
    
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
            string: "\(plantSolveBaseURL)/index.json"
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

            let siteURL = URL(string: "https://www.plantsolve.com")!
            var loadedImageURLs: [String: URL] = [:]
            for plant in indexes {
                guard let slug = plant.slug,
                      let detailURL = URL(
                          string: "\(plantSolveBaseURL)/\(slug).json"
                      ) else {
                    continue
                }

                let (detailData, detailResponse) =
                    try await URLSession.shared.data(from: detailURL)

                guard let detailHTTPResponse = detailResponse as? HTTPURLResponse,
                      (200..<300).contains(detailHTTPResponse.statusCode) else {
                    continue
                }

                let info = try JSONDecoder().decode(
                    PlantInfo.self,
                    from: detailData
                )

                if let path = info.featuredImage,
                   let imageURL = URL(string: path, relativeTo: siteURL)?.absoluteURL {
                    loadedImageURLs[plant.id] = imageURL
                }
            }

            featuredImageURLs = loadedImageURLs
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
                                plantCard(plant: plant)
                            }
                        }
                    }
                    Text("Featured Plants")
                        .font(.title2)
                        .bold()

                    ForEach(featuredPlants) { plant in
                        plantCard(plant: plant)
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
    // Plant Card
    private func plantCard(plant: PlantIndex) -> some View{
        HStack(spacing: 18){
            if let imageURL = featuredImageURLs[plant.id] {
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
        }
        .padding()
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .frame(maxWidth: .infinity)
        .background(.green.opacity(0.07))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(.green.opacity(0.3), lineWidth: 1)
        }
    }
}
#Preview {
    exploreView()
}

