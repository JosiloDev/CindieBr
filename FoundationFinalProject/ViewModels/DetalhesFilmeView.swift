//
//  DetalhesFilmeView.swift
//  FoundationFinalProject
//
//  Created by Found on 01/12/26.
//

import SwiftUI

struct DetalhesFilmeView: View {

    let filme: MovieDTO

    private let generos: [Int: String] = [
        28: "Ação",
        12: "Aventura",
        16: "Animação",
        35: "Comédia",
        80: "Crime",
        99: "Documentário",
        18: "Drama",
        10751: "Família",
        14: "Fantasia",
        36: "História",
        27: "Terror",
        10402: "Música",
        9648: "Mistério",
        10749: "Romance",
        878: "Ficção científica",
        10770: "Cinema TV",
        53: "Suspense",
        10752: "Guerra",
        37: "Faroeste"
    ]

    private var posterURL: URL? {

        guard let caminho = filme.posterPath else {
            return nil
        }

        return URL(
            string: "https://image.tmdb.org/t/p/w500\(caminho)"
        )
    }

    private var nomesGeneros: String {

        let nomes = filme.genreIds.compactMap {
            generos[$0]
        }

        return nomes.isEmpty
            ? "Gênero não informado"
            : nomes.joined(separator: " • ")
    }

    var body: some View {

        ZStack {

            Color.black
                .ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 20) {

                    // Pôster do filme

                    AsyncImage(url: posterURL) { image in

                        image
                            .resizable()
                            .scaledToFit()

                    } placeholder: {

                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .overlay {
                                ProgressView()
                                    .tint(.white)
                            }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 400)

                    // Título

                    Text(filme.title)
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)

                    // Avaliação

                    HStack(spacing: 8) {

                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)

                        Text(
                            String(format: "%.1f / 10", filme.voteAverage)
                        )
                        .foregroundColor(.white)

                    }

                    // Data de lançamento

                    VStack(alignment: .leading, spacing: 6) {

                        Text("Data de lançamento")
                            .font(.headline)
                            .foregroundColor(.purple)

                        Text(
                            filme.releaseDate ?? "Não informado"
                        )
                        .foregroundColor(.white.opacity(0.8))
                    }

                    // Gêneros

                    VStack(alignment: .leading, spacing: 6) {

                        Text("Gêneros")
                            .font(.headline)
                            .foregroundColor(.purple)

                        Text(nomesGeneros)
                            .foregroundColor(.white.opacity(0.8))
                    }

                    // Sinopse

                    VStack(alignment: .leading, spacing: 8) {

                        Text("Sinopse")
                            .font(.title2)
                            .bold()
                            .foregroundColor(.purple)

                        Text(
                            filme.overview.isEmpty
                                ? "Sinopse não disponível."
                                : filme.overview
                        )
                        .font(.body)
                        .foregroundColor(.white.opacity(0.85))
                        .lineSpacing(5)
                    }
                }
                .padding()
            }
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.black, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}
