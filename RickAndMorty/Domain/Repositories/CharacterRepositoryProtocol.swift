//
//  CharacterRepositoryProtocol.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

protocol CharacterRepositoryProtocol {
    func getCharacters(page: Int) async throws -> [CharacterEntity]
    func getCharacter(id: Int) async throws -> CharacterEntity
}
