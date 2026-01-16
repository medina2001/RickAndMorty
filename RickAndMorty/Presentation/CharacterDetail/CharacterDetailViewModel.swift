//
//  CharacterDetailViewModel.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

import Foundation
import Combine

final class CharacterDetailViewModel: ObservableObject {
    @Published var character: CharacterEntity?
    @Published var currentState: ViewState = .loading

    private let repository: CharacterRepositoryProtocol

    init(repository: CharacterRepositoryProtocol = CharacterRepository()) {
        self.repository = repository
    }

    @MainActor
    func fetchCharacter(characterID: Int) async {
        do {
            currentState = .loading
            character = try await repository.getCharacter(id: characterID)
            currentState = .presenting
        } catch {
            currentState = .error(error: error)
        }
    }
}
