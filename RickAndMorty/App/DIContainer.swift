//
//  DIContainer.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

import Foundation

final class DIContainer {
    static let shared = DIContainer()
    
    private init() {}
    
    // MARK: - Repositories
    private lazy var characterRepository: CharacterRepositoryProtocol = {
        CharacterRepository()
    }()
    
    // MARK: - ViewModels
    func makeCharacterListViewModel() -> CharacterListViewModel {
        CharacterListViewModel(repository: characterRepository)
    }
    
    func makeCharacterDetailViewModel() -> CharacterDetailViewModel {
        CharacterDetailViewModel(repository: characterRepository)
    }
}
