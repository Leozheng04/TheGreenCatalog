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
    struct PlantResponse: Decodable {
        let data: [Plant]
    }
    
    struct PlantImage: Decodable{
        let thumbnail: URL?
    }
    struct Plant: Decodable, Identifiable {
        let id: Int
        let name: String?
        let image: PlantImage?
        let sunlight: [String]?
        let watering : String?
        
        enum CodingKeys: String, CodingKey {
            case id
            case name = "common_name"
            case image =  "default_image"
            case sunlight
            case watering
        }
    }
    
    @State private var plants: [Plant] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var featuredPlants: [Plant] = []

    private let apikey: String = "sk-HAM76af885c550a1f20709"
    
    
    @MainActor
    func getPlantData() async{
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
//        Bascially prepares our url endpoint to be fetched
        guard var components = URLComponents(
            string: "https://perenual.com/api/v2/species-list"
        )
        else {
            errorMessage = "Invalid URL"
            return
        }
//        Add in the APIkey to url components
        components.queryItems = [
            URLQueryItem(name: "key", value: apikey)
        ]
        
        guard let url = components.url else{
            errorMessage = "Could not use API to build URL"
            return
        }
/*        After we have the URL we can make the request */
        do{
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode) else {
                throw URLError(.badServerResponse)
            }
            
            let result = try JSONDecoder().decode(PlantResponse.self, from: data)
            plants = result.data
            featuredPlants = Array(result.data.prefix(3))
        }
        catch{
            errorMessage = "\(error)"
        }
    }
    
    var body: some View {
        NavigationStack{
            VStack{
                Text("")
                Text("Featured plants")
                    .font(.title2)
                    .bold()
//                Testing
//                if featuredPlants.count >= 3 {
//                    Text(featuredPlants[0].name ?? "Unknown plant")
//                    Text(featuredPlants[1].name ?? "Unknown plant")
//                    Text(featuredPlants[2].name ?? "Unknown plant")
//                }

            }
            .navigationTitle("Explore Plants")
            .logoImage()
            .task{
                await getPlantData()
            }
        }
    }
}

#Preview {
    exploreView()
}

