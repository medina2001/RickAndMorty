//
//  CharacterRepositoryProtocol.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

protocol CharacterRepositoryProtocol {
    func getCharacters(page: Int, name: String?, status: CharacterEntity.Status?) async throws -> CharacterPageEntity
    func getCharacter(id: Int) async throws -> CharacterEntity
}
