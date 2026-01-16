//
//  CharacterListViewModel.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

import Foundation
import Combine

final class CharacterListViewModel: ObservableObject {
    @Published var characters: [CharacterEntity] = []
    @Published var currentPage: Int = 1
    @Published var currentState: ViewState = .loading
    @Published var searchText: String = ""
    @Published var selectedStatus: CharacterEntity.Status? = nil
    @Published var loadingMoreCharacters: Bool = false
    
    private var hasMorePages: Bool = true

    private let repository: CharacterRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()

    init(repository: CharacterRepositoryProtocol) {
        self.repository = repository
        setupSearchDebounce()
    }

    private func setupSearchDebounce() {
        Publishers.CombineLatest($searchText, $selectedStatus)
            .dropFirst()
            .debounce(for: .milliseconds(400), scheduler: DispatchQueue.main)
            .sink { [weak self] _, _ in
                Task { @MainActor in
                    await self?.resetAndFetch()
                }
            }
            .store(in: &cancellables)
    }

    @MainActor
    private func resetAndFetch() async {
        currentPage = 1
        characters = []
        hasMorePages = true
        await fetchCharacters()
    }

    @MainActor
    func fetchCharacters() async {
        guard hasMorePages || characters.isEmpty else { return }
        
        do {
            if characters.isEmpty {
                currentState = .loading
            } else {
                loadingMoreCharacters = true
            }
            
            let pageEntity = try await repository.getCharacters(
                page: currentPage,
                name: searchText.isEmpty ? nil : searchText,
                status: selectedStatus
            )
            
            characters.append(contentsOf: pageEntity.results)
            hasMorePages = pageEntity.info.next != nil
            currentState = characters.isEmpty ? .empty : .presenting
            loadingMoreCharacters = false
        } catch {
            currentState = .error(error: error)
            loadingMoreCharacters = false
        }
    }

    @MainActor
    func fetchNextPage() async {
        guard hasMorePages && !loadingMoreCharacters else { return }
        currentPage += 1
        await fetchCharacters()
    }
}
