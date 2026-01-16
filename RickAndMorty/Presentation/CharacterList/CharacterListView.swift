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

    var body: some View {
        Group {
            switch viewModel.currentState {
            case .loading:
                ProgressView()
                    .padding()
            case .presenting:
                charactersList()
            case .empty:
                ContentUnavailableView("No characters found", systemImage: "magnifyingglass")
            case .error(_):
                VStack {
                    Text("Something Happened")
                    Button {
                        Task {
                            await viewModel.fetchCharacters()
                        }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.trianglehead.2.clockwise")
                                .foregroundStyle(.black)
                            Text("Try again")
                                .foregroundStyle(.black)
                        }
                        .padding()
                        .background(.primary)
                        .cornerRadius(10)
                    }
                }
            }
        }
        .task {
            await viewModel.fetchCharacters()
        }
        .searchable(text: $viewModel.searchText, prompt: "Search by name")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                statusFilterMenu()
            }
        }
    }

    @ViewBuilder
    private func statusFilterMenu() -> some View {
        Menu {
            Button {
                viewModel.selectedStatus = nil
            } label: {
                if viewModel.selectedStatus == nil {
                    Label("All", systemImage: "checkmark")
                } else {
                    Text("All")
                }
            }
            
            Button {
                viewModel.selectedStatus = .alive
            } label: {
                if viewModel.selectedStatus == .alive {
                    Label("Alive", systemImage: "checkmark")
                } else {
                    Text("Alive")
                }
            }
            
            Button {
                viewModel.selectedStatus = .dead
            } label: {
                if viewModel.selectedStatus == .dead {
                    Label("Dead", systemImage: "checkmark")
                } else {
                    Text("Dead")
                }
            }
            
            Button {
                viewModel.selectedStatus = .unknown
            } label: {
                if viewModel.selectedStatus == .unknown {
                    Label("Unknown", systemImage: "checkmark")
                } else {
                    Text("Unknown")
                }
            }
        } label: {
            Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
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
                    .onAppear {
                        if character == viewModel.characters.last {
                            Task {
                                await viewModel.fetchNextPage()
                            }
                        }
                    }
                }
                if viewModel.loadingMoreCharacters {
                    HStack {
                        Spacer()
                        ProgressView()
                            .padding()
                        Spacer()
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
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
                    .foregroundColor(.primary)
                if let status = character.status?.rawValue {
                    Text(status)
                        .foregroundColor(.primary)
                }
                Text(character.species)
                    .foregroundColor(.primary)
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
    let container = DIContainer()
    return CharacterListView(viewModel: container.makeCharacterListViewModel())
        .environmentObject(AppCoordinator())
}
