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
        VStack(alignment: .center) {
            AsyncImage(url: URL(string: character.image)) { image in
                image
                    .resizable()
                    .scaledToFit()
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(radius: 16)
            } placeholder: {
                RoundedRectangle(cornerRadius: 16)
                    .frame(height: 220)
                    .shadow(radius: 16)
            }

            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    if let status = character.status?.rawValue {
                        Text(status)
                    }
                    Text(character.species)
                    Text(character.gender)
                    Text(character.origin.name)
                    Text(character.location.name)
                    Text(character.episode.count.description)
                }
                Spacer()
            }

            Spacer()
        }
        .padding()
        .navigationBarTitleDisplayMode(.large)
        .navigationTitle(character.name)
    }

    @ViewBuilder
    private func loadingCharacterView() -> some View {
        VStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 16)
                .frame(height: 220)
                .shadow(radius: 16)
                .redacted(reason: .placeholder)

            VStack(alignment: .leading, spacing: 8) {
                Text("Placeholder text")
                    .redacted(reason: .placeholder)
                Text("Placeholder text")
                    .redacted(reason: .placeholder)
                Text("Placeholder text")
                    .redacted(reason: .placeholder)
                Text("Placeholder text")
                    .redacted(reason: .placeholder)
                Text("Placeholder text")
                    .redacted(reason: .placeholder)
                Text("Placeholder text")
                    .redacted(reason: .placeholder)
            }
            Spacer()
        }
        .padding()
        .navigationBarTitleDisplayMode(.large)
        .navigationTitle("Loading...")
        .overlay {
            ProgressView()
        }
    }
}

#Preview {
    NavigationStack {
        CharacterDetailView(
            viewModel: DIContainer.shared.makeCharacterDetailViewModel(),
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
