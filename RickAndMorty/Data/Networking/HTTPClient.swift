//
//  HTTPClient.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/14/26.
//

import Foundation

public final class HTTPClient: HTTPClientProtocol {

    func fetchData<T: Decodable>(from path: Path, query: [URLQueryItem], body: Data? = nil, httpMethod: HTTPMethod) async throws -> T {

        var urlComponents = URLComponents()
        urlComponents.scheme = "https"
        urlComponents.path = path.path
        urlComponents.host = "rickandmortyapi.com"
        if !query.isEmpty {
            urlComponents.queryItems = query
        }

        guard let url = urlComponents.url else {
            throw NetworkError.failedToCreateURLComponents
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw NetworkError.invalidResponse
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingError(error: error)
        }
    }
}
