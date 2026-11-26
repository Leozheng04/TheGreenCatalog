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
    
    @State private var plants: [PlantIndex] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    @State private var featuredPlants: [PlantIndex] = []
    
    let plantSolveBaseURL = "https://www.plantsolve.com/api/v1/plants"
    
    
    @MainActor
    func getPlantData() async{
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        guard let url = URL(string: "\(plantSolveBaseURL)/index.json")else{
            errorMessage = "Invalid URL"
            return
        }
        do{
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode) else {
                throw URLError(.badServerResponse)
            }
            
            plants = try await JSONDecoder().decode([PlantIndex].self, from: data)
            featuredPlants = Array(plants.prefix(3))
        }
        catch{
            errorMessage = error.localizedDescription
        }
    }
    
    var body: some View {
        NavigationStack{
            VStack{
                Text("")
                Text("Featured Plants")
                    .font(.title2)
                    .bold()
//                Testing
//                if featuredPlants.count >= 3 {
//                    Text(featuredPlants[0].name ?? "Unknown plant")
//                    Text(featuredPlants[1].name ?? "Unknown plant")
//                    Text(featuredPlants[2].name ?? "Unknown plant")
//                }
                VStack(spacing: 16){
                        ForEach(featuredPlants){ plant in
                            plantCard(plant: plant)
                        }
                }
            }
            .navigationTitle("Explore Plants")
            .logoImage()
            .task{
                await getPlantData()
            }
        }
    }
    // Plant Card
    private func plantCard(plant: PlantIndex) -> some View{
        HStack(spacing: 18){
//            AsyncImage(url: plant.image?.thumbnail) { phase in
//                if let image = phase.image {
//                    image
//                        .resizable()
//                        .scaledToFill()
//                } else if phase.error != nil {
//                    Image(systemName: "leaf")
//                        .foregroundStyle(.green)
//                } else {
//                    ProgressView()
//                }
//            }
//                .frame(width: 100, height: 100)
//                .background(.green.opacity(0.12))
//                .clipShape(RoundedRectangle(cornerRadius: 12))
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

