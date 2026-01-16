//
//  NetworkError.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/14/26.
//

enum NetworkError: Error {
    case invalidURL
    case failedToCreateURLComponents
    case invalidResponse
    case decodingError(error: Error)
}
