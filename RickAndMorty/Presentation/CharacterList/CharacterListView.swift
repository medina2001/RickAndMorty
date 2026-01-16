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
                VStack {
                    Image(systemName: "magnifyingglass")
                        .font(.title)
                        .padding()
                    Text("No characters found!")
                        .font(.title.bold())
                        .padding()
                        .multilineTextAlignment(.center)

                    tryAgainButton()
                }
            case .error(_):
                VStack {
                    Text("Something Happened!")
                        .font(.title.bold())
                        .padding()
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)

                    tryAgainButton()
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
                    characterCard(character: character)
                        .onTapGesture {
                            coordinator.showCharacterDetail(character: character)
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
        HStack(spacing: 8) {
            AsyncImage(url: URL(string: character.image)) { image in
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
            } placeholder: {
                Circle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 80, height: 80)
                    .overlay(ProgressView())
            }
            .padding(4)

            VStack(alignment: .leading, spacing: 6) {
                Text(character.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)

                Text(character.species)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding(.vertical, 4)

            Spacer()

            VStack {
                if let status = character.status {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(statusColor(for: status))
                            .frame(width: 8, height: 8)
                        Text(status.rawValue)
                            .font(.caption.bold())
                            .foregroundColor(statusColor(for: status))
                    }
                }
                Spacer()
            }
            .padding()
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.systemGray5), lineWidth: 0.5)
        )
        .padding(.horizontal)
    }

    @ViewBuilder
    private func tryAgainButton() -> some View {
        Button {
            Task {
                await viewModel.fetchCharacters()
            }
        } label: {
            HStack {
                Image(systemName: "arrow.clockwise")
                Text("Try again")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.accentColor)
            .foregroundStyle(.white)
            .clipShape(Capsule())
        }
    }

    private func statusColor(for status: CharacterEntity.Status?) -> Color {
        switch status {
        case .alive:
            return .green
        case .dead:
            return .red
        case .unknown, .none:
            return .gray
        }
    }
}

#Preview {
    let container = DIContainer()
    return CharacterListView(viewModel: container.makeCharacterListViewModel())
        .environmentObject(AppCoordinator())
}
