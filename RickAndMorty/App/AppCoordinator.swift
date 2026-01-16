//
//  AppCoordinator.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

import SwiftUI
import Combine

final class AppCoordinator: ObservableObject {
    @Published var path = NavigationPath()
    
    func showCharacterDetail(character: CharacterEntity) {
        path.append(character)
    }
    
    func pop() {
        path.removeLast()
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
}
