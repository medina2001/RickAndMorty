//
//  CharacterDetailView.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

import SwiftUI

struct CharacterDetailView: View {
    @StateObject var viewModel: CharacterDetailViewModel
    let character: CharacterEntity

    var body: some View {
        VStack {
            switch viewModel.currentState {
            case .loading:
                loadingCharacterView()
            case .presenting:
                if let character = viewModel.character {
                    characterView(for: character)
                }
            case .empty:
                VStack(spacing: 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.title)
                        .padding()
                    Text("No character information found!")
                        .font(.title.bold())
                        .padding()
                        .multilineTextAlignment(.center)
                    
                    tryAgainButton()
                }
            case .error(_):
                VStack(spacing: 16) {
                    Text("Something Happened!")
                        .font(.title.bold())
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)

                    tryAgainButton()
                }
            }
        }
        .navigationTitle("Character Details")
        .frame(maxWidth: .infinity)
        .task {
            await viewModel.fetchCharacter(characterID: character.id)
        }
    }

    @ViewBuilder
    private func characterView(for character: CharacterEntity) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                AsyncImage(url: URL(string: character.image)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 280, height: 280)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(statusColor(for: character.status), lineWidth: 6)
                        )
                        .shadow(color: statusColor(for: character.status).opacity(0.3), radius: 20)
                } placeholder: {
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 280, height: 280)
                        .overlay(ProgressView())
                }
                .padding(.top, 20)

                Text(character.name)
                    .font(.title.bold())

                if let status = character.status {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(statusColor(for: status))
                            .frame(width: 12, height: 12)
                        Text(status.rawValue)
                            .font(.headline)
                            .foregroundColor(statusColor(for: status))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(statusColor(for: status).opacity(0.15))
                    )
                }
                
                VStack(spacing: 16) {
                    infoCard(icon: "person.fill", title: "Species", value: character.species)
                    infoCard(icon: "figure.stand", title: "Gender", value: character.gender)
                    infoCard(icon: "globe", title: "Origin", value: character.origin.name)
                    infoCard(icon: "location.fill", title: "Last Location", value: character.location.name)
                    infoCard(icon: "tv.fill", title: "Episodes", value: "\(character.episode.count)")
                }
                .padding(.horizontal)
                
                Spacer(minLength: 20)
            }
        }
    }
    
    @ViewBuilder
    private func infoCard(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(Color.accentColor.opacity(0.15))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.systemGray5), lineWidth: 0.5)
        )
    }

    @ViewBuilder
    private func loadingCharacterView() -> some View {
        ScrollView {
            VStack(spacing: 24) {
                Circle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 280, height: 280)
                    .redacted(reason: .placeholder)
                    .padding(.top, 20)
                
                Capsule()
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 100, height: 32)
                    .redacted(reason: .placeholder)
                
                VStack(spacing: 16) {
                    ForEach(0..<5, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 72)
                            .redacted(reason: .placeholder)
                    }
                }
                .padding(.horizontal)
                
                Spacer(minLength: 20)
            }
        }
        .navigationBarTitleDisplayMode(.large)
        .navigationTitle("Loading...")
    }

    @ViewBuilder
    private func tryAgainButton() -> some View {
        Button {
            Task {
                await viewModel.fetchCharacter(characterID: character.id)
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
        default:
            return .gray
        }
    }
}

#Preview {
    let container = DIContainer()
    return NavigationStack {
        CharacterDetailView(
            viewModel: container.makeCharacterDetailViewModel(),
            character: CharacterEntity(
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
        )
    }
}
