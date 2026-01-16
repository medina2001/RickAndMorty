//
//  CharacterRepository.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

import Foundation

final class CharacterRepository: CharacterRepositoryProtocol {

    private let httpClient = HTTPClient()

    func getCharacters(page: Int) async throws -> [CharacterEntity] {
        // TODO: Separate into getPage and getCharacters
        let page: CharacterPageEntity = try await httpClient.fetchData(from: .characterList, query: [URLQueryItem(name: "page", value: page.description)], httpMethod: .get)
        return page.results
    }

    func getCharacter(id: Int) async throws -> CharacterEntity {
        let character: CharacterEntity = try await httpClient.fetchData(from: .character(id: id), query: [], httpMethod: .get)
        return character
    }
}
