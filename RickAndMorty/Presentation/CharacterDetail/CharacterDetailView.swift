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
                Text("Nothing here...")
            case .error(let error):
                Text("Something happened: \(error.localizedDescription)")
            }
        }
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
        .navigationBarTitleDisplayMode(.large)
        .navigationTitle(character.name)
    }
    
    @ViewBuilder
    private func infoCard(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(Color.blue.opacity(0.1))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body)
                    .fontWeight(.medium)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
        )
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
