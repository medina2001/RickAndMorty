//
//  Path.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//


enum Path {
    case characterList
    case character(id: Int)
    case characterSearch
    case characterFilter

    var path: String {
        switch self {
        case .characterList:
            return "/api/character/"
        case .character(id: let id):
            return "/api/character/\(id)"
        case .characterSearch:
            return "/api/character/"
        case .characterFilter:
            return "/api/character/"
        }
    }
}