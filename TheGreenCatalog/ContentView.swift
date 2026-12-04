//
//  ContentView.swift
//  TheGreenCatalog
//
//  Created by Leo Zheng on 10/29/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("appAppearance") private var appearance = AppAppearance.system

    var body: some View {
        TabView{
            Tab(Constants.homeString, systemImage: Constants.homeIconString){
                HomeView()
            }
            Tab(Constants.exploreString, systemImage:Constants.exploreIconString){
                exploreView()
            }
            Tab(Constants.favoriteString, systemImage: Constants.favoriteIconString){
                FavoritesView()
            }
            Tab(Constants.settingString, systemImage:Constants.settingIconString){
                SettingsView(appearance: $appearance)
            }
            
        }
        .preferredColorScheme(appearance.colorScheme)
    }
}

#Preview {
    ContentView()
}
