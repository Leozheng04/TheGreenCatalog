//
//  exploreView.swift
//  TheGreenCatalog
//
//  Created by Leo Zheng on 10/29/26.
//

import SwiftUI
import Foundation

struct exploreView: View {
    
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
    @State private var error: Error?
    
    @MainActor
    func getPlantData() async{
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        
        
    }
    

    var body: some View {
        NavigationStack{
            Text("")
                .navigationTitle("Explore Plants")
                .logoImage()
                
        }
    }
}

#Preview {
    exploreView()
}

