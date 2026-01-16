//
//  CharacterListView.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/14/26.
//

import SwiftUI

struct CharacterListView: View {
    @StateObject var viewModel: CharacterListViewModel
    @EnvironmentObject var coordinator: AppCoordinator
    @State private var searchText = ""

    private var filteredCharacters: [CharacterEntity] {
        if searchText.isEmpty {
            return viewModel.characters
        } else {
            return viewModel.characters.filter { character in
                character.name.range(of: searchText, options: .caseInsensitive) != nil
            }
        }
    }

    var body: some View {
        Group {
            switch viewModel.currentState {
            case .loading:
                ProgressView()
                    .padding()
            case .presenting:
                charactersList()
            case .empty:
                Text("No characters found.")
            case .error(let error):
                VStack {
                    Text("Error: \(error.localizedDescription)")
                    Button {
                        Task {
                            await viewModel.fetchCharacters()
                        }
                    } label: {
                        Text("Try again")
                    }
                }
            }
        }
        .task {
            await viewModel.fetchCharacters()
        }
    }

    @ViewBuilder
    private func charactersList() -> some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(minimum: 100)), count: 1), alignment: .leading, spacing: 8) {
                ForEach(viewModel.characters) { character in
                    Button {
                        coordinator.showCharacterDetail(character: character)
                    } label: {
                        characterCard(character: character)
                    }
                }
            }
            // TODO: Fetch next page when next to bottom
        }
        .scrollIndicators(.hidden)
        .searchable(text: $searchText, prompt: "Search characters")
    }

    @ViewBuilder
    private func characterCard(character: CharacterEntity) -> some View {
        HStack {
            AsyncImage(url: URL(string: character.image)) { image in
                image
                    .resizable()
                    .frame(width: 90, height: 90)
                    .clipShape(Circle())
                    .shadow(radius: 10)
            } placeholder: {
                Circle()
                    .frame(width: 90, height: 90)
                    .redacted(reason: .placeholder)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(character.name)
                    .foregroundColor(.white)
                if let status = character.status?.rawValue {
                    Text(status)
                        .foregroundColor(.white)
                }
                Text(character.species)
                    .foregroundColor(.white)
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .foregroundStyle(Color(.secondarySystemGroupedBackground))
        }
    }

    
}

#Preview {
    CharacterListView(viewModel: DIContainer.shared.makeCharacterListViewModel())
        .environmentObject(AppCoordinator())
}
