//
//  CharacterRepository.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

import Foundation

final class CharacterRepository: CharacterRepositoryProtocol {

    private let httpClient: HTTPClient

    init(httpClient: HTTPClient) {
        self.httpClient = httpClient
    }

    func getCharacters(page: Int, name: String?, status: CharacterEntity.Status?) async throws -> CharacterPageEntity {
        var queryItems = [URLQueryItem(name: "page", value: page.description)]
        
        if let name = name {
            queryItems.append(URLQueryItem(name: "name", value: name))
        }
        
        if let status = status {
            queryItems.append(URLQueryItem(name: "status", value: status.rawValue.lowercased()))
        }
        
        let page: CharacterPageEntity = try await httpClient.fetchData(
            from: .characterList,
            query: queryItems,
            httpMethod: .get
        )
        return page
    }

    func getCharacter(id: Int) async throws -> CharacterEntity {
        let character: CharacterEntity = try await httpClient.fetchData(from: .character(id: id), query: [], httpMethod: .get)
        return character
    }
}
