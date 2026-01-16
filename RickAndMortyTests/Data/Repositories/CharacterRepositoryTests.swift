//
//  CharacterRepositoryTests.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/16/26.
//

import XCTest
@testable import RickAndMorty

final class CharacterRepositoryTests: XCTestCase {
    
    var sut: CharacterRepository!
    var mockHTTPClient: MockHTTPClient!
    
    override func setUp() {
        super.setUp()
        mockHTTPClient = MockHTTPClient()
        sut = CharacterRepository(httpClient: mockHTTPClient)
    }
    
    override func tearDown() {
        sut = nil
        mockHTTPClient = nil
        super.tearDown()
    }
    
    func test_getCharacters_validJSON_decodesSuccessfully() async throws {
        let jsonString = """
        {
            "info": {
                "count": 1,
                "pages": 1,
                "next": null,
                "prev": null
            },
            "results": [
                {
                    "id": 1,
                    "name": "Rick Sanchez",
                    "status": "Alive",
                    "species": "Human",
                    "type": "",
                    "gender": "Male",
                    "origin": {"name": "Earth", "url": ""},
                    "location": {"name": "Earth", "url": ""},
                    "image": "",
                    "episode": [],
                    "url": "",
                    "created": ""
                }
            ]
        }
        """
        mockHTTPClient.mockData = jsonString.data(using: .utf8)
        
        let result = try await sut.getCharacters(page: 1, name: nil, status: nil)
        
        let resultsCount = await result.results.count
        let firstName = await result.results.first?.name
        let firstStatus = await result.results.first?.status
        let infoCount = await result.info.count

        XCTAssertEqual(resultsCount, 1)
        XCTAssertEqual(firstName, "Rick Sanchez")
        XCTAssertEqual(firstStatus, .alive)
        XCTAssertEqual(infoCount, 1)
    }
    
    func test_getCharacters_networkError_throwsError() async {
        mockHTTPClient.mockError = NetworkError.invalidResponse
        
        do {
            _ = try await sut.getCharacters(page: 1, name: nil, status: nil)
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }
    
    func test_getCharacters_malformedJSON_throwsDecodingError() async {
        mockHTTPClient.mockData = "invalid json".data(using: .utf8)
        
        do {
            _ = try await sut.getCharacters(page: 1, name: nil, status: nil)
            XCTFail("Expected decoding error")
        } catch {
            XCTAssertTrue(error is DecodingError)
        }
    }
    
    func test_getCharacter_validJSON_decodesSuccessfully() async throws {
        let jsonString = """
        {
            "id": 1,
            "name": "Rick Sanchez",
            "status": "Alive",
            "species": "Human",
            "type": "",
            "gender": "Male",
            "origin": {"name": "Earth", "url": ""},
            "location": {"name": "Earth", "url": ""},
            "image": "",
            "episode": [],
            "url": "",
            "created": ""
        }
        """
        mockHTTPClient.mockData = jsonString.data(using: .utf8)
        
        let result = try await sut.getCharacter(id: 1)
        
        let characterId = await result.id
        let characterName = await result.name
        let characterStatus = await result.status

        XCTAssertEqual(characterId, 1)
        XCTAssertEqual(characterName, "Rick Sanchez")
        XCTAssertEqual(characterStatus, .alive)
    }
    
    func test_getCharacter_networkError_throwsError() async {
        mockHTTPClient.mockError = NetworkError.failedToCreateURLComponents
        
        do {
            _ = try await sut.getCharacter(id: 1)
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }
}

