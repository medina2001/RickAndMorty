//
//  HTTPClientProtocol.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/16/26.
//

import Foundation

protocol HTTPClientProtocol {
    func fetchData<T: Decodable>(from path: Path, query: [URLQueryItem], body: Data?, httpMethod: HTTPMethod) async throws -> T
}
