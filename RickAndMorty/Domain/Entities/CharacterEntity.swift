//
//  CharacterEntity.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/14/26.
//

struct CharacterEntity: Codable, Identifiable, Hashable {

    let id: Int
    let name: String
    let status: Status?
    let species: String
    let type: String
    let gender: String
    let origin: Origin
    let location: Location
    let image: String
    let episode: [String]
    let url: String
    let created: String

    enum Status: String, Codable {
        case alive = "Alive"
        case dead = "Dead"
        case unknown = "unknown"
    }

    struct Origin: Codable, Hashable {
        let name: String
        let url: String
    }

    struct Location: Codable, Hashable {
        let name: String
        let url: String
    }

    static func == (lhs: CharacterEntity, rhs: CharacterEntity) -> Bool {
        return lhs.id == rhs.id
    }
}
