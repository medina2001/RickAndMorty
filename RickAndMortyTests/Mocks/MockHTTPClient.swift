//
//  MockHTTPClient.swift
//  RickAndMortyTests
//
//  Created by Gabriel Maciel on 1/16/26.
//

import Foundation
@testable import RickAndMorty

final class MockHTTPClient: HTTPClientProtocol {
    var mockData: Data?
    var mockError: Error?
    
    func fetchData<T: Decodable>(from path: Path, query: [URLQueryItem], body: Data?, httpMethod: HTTPMethod) async throws -> T {
        if let error = mockError {
            throw error
        }
        
        guard let data = mockData else {
            throw NetworkError.invalidResponse
        }
        
        return try JSONDecoder().decode(T.self, from: data)
    }
}
