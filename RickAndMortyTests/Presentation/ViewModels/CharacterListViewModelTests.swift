//
//  CharacterListViewModelTests.swift
//  RickAndMortyTests
//
//  Created by Gabriel Maciel on 1/16/26.
//

import XCTest
@testable import RickAndMorty

@MainActor
final class CharacterListViewModelTests: XCTestCase {
    
    var sut: CharacterListViewModel!
    var mockRepository: MockCharacterRepository!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockCharacterRepository()
        sut = CharacterListViewModel(repository: mockRepository)
    }
    
    override func tearDown() {
        sut = nil
        mockRepository = nil
        super.tearDown()
    }
    
    func test_fetchCharacters_success_updatesStateToPresenting() async {
        let mockCharacters = [
            CharacterEntity(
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
        ]
        let mockPage = CharacterPageEntity(
            info: CharacterPageEntity.Info(count: 1, pages: 1, next: nil, prev: nil),
            results: mockCharacters
        )
        mockRepository.mockResult = .success(mockPage)
        
        await sut.fetchCharacters()
        
        if case .presenting = sut.currentState {
            XCTAssertEqual(sut.characters.count, 1)
            XCTAssertEqual(sut.characters.first?.name, "Rick Sanchez")
        } else {
            XCTFail("Expected presenting state")
        }
    }
    
    func test_fetchCharacters_failure_updatesStateToError() async {
        mockRepository.mockResult = .failure(NetworkError.invalidResponse)
        
        await sut.fetchCharacters()
        
        if case .error = sut.currentState {
            XCTAssertTrue(true)
        } else {
            XCTFail("Expected error state")
        }
    }
    
    func test_fetchCharacters_emptyResults_updatesStateToEmpty() async {
        let mockPage = CharacterPageEntity(
            info: CharacterPageEntity.Info(count: 0, pages: 0, next: nil, prev: nil),
            results: []
        )
        mockRepository.mockResult = .success(mockPage)
        
        await sut.fetchCharacters()
        
        if case .empty = sut.currentState {
            XCTAssertTrue(true)
        } else {
            XCTFail("Expected empty state")
        }
    }
    
    func test_searchTextChange_resetsToPageOne() async {
        let mockPage = CharacterPageEntity(
            info: CharacterPageEntity.Info(count: 1, pages: 2, next: "next", prev: nil),
            results: []
        )
        mockRepository.mockResult = .success(mockPage)
        
        await sut.fetchCharacters()
        await sut.fetchNextPage()
        XCTAssertEqual(sut.currentPage, 2)
        
        sut.searchText = "Rick"
        try? await Task.sleep(for: .milliseconds(500))

        XCTAssertEqual(sut.currentPage, 1)
        XCTAssertEqual(mockRepository.lastCalledName, "Rick")
    }
    
    func test_statusFilterChange_resetsToPageOne() async {
        let mockPage = CharacterPageEntity(
            info: CharacterPageEntity.Info(count: 1, pages: 2, next: "next", prev: nil),
            results: []
        )
        mockRepository.mockResult = .success(mockPage)
        
        await sut.fetchCharacters()
        await sut.fetchNextPage()
        XCTAssertEqual(sut.currentPage, 2)
        
        sut.selectedStatus = .alive
        try? await Task.sleep(for: .milliseconds(500))

        XCTAssertEqual(sut.currentPage, 1)
        XCTAssertEqual(mockRepository.lastCalledStatus, .alive)
    }
    
    func test_fetchNextPage_incrementsPageNumber() async {
        let mockPage = CharacterPageEntity(
            info: CharacterPageEntity.Info(count: 1, pages: 2, next: "next", prev: nil),
            results: []
        )
        mockRepository.mockResult = .success(mockPage)
        
        await sut.fetchCharacters()
        XCTAssertEqual(sut.currentPage, 1)
        
        await sut.fetchNextPage()
        XCTAssertEqual(sut.currentPage, 2)
    }
    
    func test_fetchNextPage_whenNoMorePages_doesNotFetch() async {
        let mockPage = CharacterPageEntity(
            info: CharacterPageEntity.Info(count: 1, pages: 1, next: nil, prev: nil),
            results: []
        )
        mockRepository.mockResult = .success(mockPage)
        
        await sut.fetchCharacters()
        let initialCallCount = mockRepository.getCharactersCallCount
        
        await sut.fetchNextPage()
        
        XCTAssertEqual(mockRepository.getCharactersCallCount, initialCallCount)
    }
}

