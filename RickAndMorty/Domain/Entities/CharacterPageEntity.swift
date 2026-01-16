//
//  CharacterPageEntity.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

struct CharacterPageEntity: Codable {
    let info: Info
    let results: [CharacterEntity]

    struct Info: Codable {
        let count: Int
        let pages: Int
        let next: String?
        let prev: String?
    }
}
