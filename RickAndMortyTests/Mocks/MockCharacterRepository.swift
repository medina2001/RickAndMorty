//
//  MockCharacterRepository.swift
//  RickAndMortyTests
//
//  Created by Gabriel Maciel on 1/16/26.
//

import Foundation
@testable import RickAndMorty

final class MockCharacterRepository: CharacterRepositoryProtocol {
    var mockResult: Result<CharacterPageEntity, Error>!
    var mockCharacterResult: Result<CharacterEntity, Error>!
    
    var getCharactersCallCount = 0
    var lastCalledPage: Int?
    var lastCalledName: String?
    var lastCalledStatus: CharacterEntity.Status?
    
    func getCharacters(page: Int, name: String?, status: CharacterEntity.Status?) async throws -> CharacterPageEntity {
        getCharactersCallCount += 1
        lastCalledPage = page
        lastCalledName = name
        lastCalledStatus = status
        
        switch mockResult! {
        case .success(let page):
            return page
        case .failure(let error):
            throw error
        }
    }
    
    func getCharacter(id: Int) async throws -> CharacterEntity {
        switch mockCharacterResult! {
        case .success(let character):
            return character
        case .failure(let error):
            throw error
        }
    }
}
