//
//  RickAndMortyApp.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/14/26.
//

import SwiftUI

@main
struct RickAndMortyApp: App {
    @StateObject private var coordinator = AppCoordinator()
    private let container = DIContainer.shared
    
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $coordinator.path) {
                CharacterListView(viewModel: container.makeCharacterListViewModel())
                    .navigationDestination(for: CharacterEntity.self) { character in
                        CharacterDetailView(
                            viewModel: container.makeCharacterDetailViewModel(),
                            character: character
                        )
                    }
            }
            .environmentObject(coordinator)
        }
    }
}
