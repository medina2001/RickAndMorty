//
//  DIContainer.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

import Foundation

final class DIContainer {
    private lazy var characterRepository: CharacterRepositoryProtocol = {
        CharacterRepository(httpClient: httpClient)
    }()
    
    private lazy var httpClient: HTTPClientProtocol = {
        HTTPClient()
    }()
    
    func makeCharacterListViewModel() -> CharacterListViewModel {
        CharacterListViewModel(repository: characterRepository)
    }
    
    func makeCharacterDetailViewModel() -> CharacterDetailViewModel {
        CharacterDetailViewModel(repository: characterRepository)
    }
}
