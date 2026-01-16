//
//  CharacterListViewModel.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

import Foundation
import Combine

final class CharacterListViewModel: ObservableObject {
    @Published var characters: [CharacterEntity] = []
    @Published var currentPage: Int = 1
    @Published var currentState: ViewState = .loading

    private let repository: CharacterRepositoryProtocol

    init(repository: CharacterRepositoryProtocol = CharacterRepository()) {
        self.repository = repository
    }

    @MainActor
    func fetchCharacters() async {
        do {
            currentState = .loading
            characters = try await repository.getCharacters(page: currentPage)
            currentState = .presenting
        } catch {
            currentState = .error(error: error)
        }
    }
}
