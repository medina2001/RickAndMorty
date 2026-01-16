//
//  CharacterDetailViewModelTests.swift
//  RickAndMortyTests
//
//  Created by Gabriel Maciel on 1/16/26.
//

import XCTest
@testable import RickAndMorty

@MainActor
final class CharacterDetailViewModelTests: XCTestCase {

    var sut: CharacterDetailViewModel!
    var mockRepository: MockCharacterRepository!

    override func setUp() {
        super.setUp()
        mockRepository = MockCharacterRepository()
        sut = CharacterDetailViewModel(repository: mockRepository)
    }

    override func tearDown() {
        sut = nil
        mockRepository = nil
        super.tearDown()
    }

    func test_fetchCharacterDetail_success_updatesStateToPresenting() async {
        let mockCharacter = CharacterEntity(
            id: 1,
            name: "Rick Sanchez",
            status: .alive,
            species: "Human",
            type: "",
            gender: "Male",
            origin: CharacterEntity.Origin(name: "Earth", url: ""),
            location: CharacterEntity.Location(name: "Earth", url: ""),
            image: "",
            episode: [],
            url: "",
            created: ""
        )
        mockRepository.mockCharacterResult = .success(mockCharacter)

        await sut.fetchCharacter(characterID: 1)

        if case .presenting = sut.currentState {
            XCTAssertEqual(sut.character?.name, "Rick Sanchez")
            XCTAssertEqual(sut.character?.species, "Human")
        } else {
            XCTFail("Expected presenting state")
        }
    }

    func test_fetchCharacter_failure_updatesStateToError() async {
        mockRepository.mockCharacterResult = .failure(NetworkError.invalidResponse)
        
        await sut.fetchCharacter(characterID: 1)
        
        if case .error = sut.currentState {
            XCTAssertNil(sut.character)
        } else {
            XCTFail("Expected error state")
        }
    }
    
    func test_fetchCharacter_networkError_updatesStateToError() async {
        mockRepository.mockCharacterResult = .failure(NetworkError.failedToCreateURLComponents)
        
        await sut.fetchCharacter(characterID: 999)
        
        if case .error(let error) = sut.currentState {
            XCTAssertTrue(error is NetworkError)
        } else {
            XCTFail("Expected error state")
        }
    }
    
    func test_fetchCharacter_populatesAllCharacterProperties() async {
        let mockCharacter = CharacterEntity(
            id: 2,
            name: "Morty Smith",
            status: .alive,
            species: "Human",
            type: "",
            gender: "Male",
            origin: CharacterEntity.Origin(name: "Earth (C-137)", url: ""),
            location: CharacterEntity.Location(name: "Citadel of Ricks", url: ""),
            image: "https://rickandmortyapi.com/api/character/avatar/2.jpeg",
            episode: [
                "https://rickandmortyapi.com/api/episode/1",
                "https://rickandmortyapi.com/api/episode/2"
            ],
            url: "",
            created: ""
        )
        mockRepository.mockCharacterResult = .success(mockCharacter)
        
        await sut.fetchCharacter(characterID: 2)
        
        XCTAssertEqual(sut.character?.id, 2)
        XCTAssertEqual(sut.character?.name, "Morty Smith")
        XCTAssertEqual(sut.character?.species, "Human")
        XCTAssertEqual(sut.character?.gender, "Male")
        XCTAssertEqual(sut.character?.origin.name, "Earth (C-137)")
        XCTAssertEqual(sut.character?.location.name, "Citadel of Ricks")
        XCTAssertEqual(sut.character?.episode.count, 2)
    }
}
