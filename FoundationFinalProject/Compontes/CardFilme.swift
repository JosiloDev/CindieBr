//
//  CardFilme.swift
//  FoundationFinalProject
//
//  Created by Found on 01/12/26.
//

import SwiftUI

struct CardFilme: View {

    let filme: MovieDTO

    private var posterURL: URL? {

        guard let caminho = filme.posterPath else {
            return nil
        }

        return URL(
            string: "https://image.tmdb.org/t/p/w500\(caminho)"
        )
    }

    var body: some View {

        NavigationLink(
            destination: DetalhesFilmeView(filme: filme)
        ) {

            ZStack(alignment: .bottomLeading) {

                AsyncImage(url: posterURL) { image in

                    image
                        .resizable()
                        .scaledToFill()

                } placeholder: {

                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay {

                            ProgressView()
                                .tint(.white)
                        }
                }

                LinearGradient(
                    colors: [
                        .clear,
                        .black.opacity(0.85)
                    ],
                    startPoint: .center,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 3) {

                    Text(String(filme.releaseDate?.prefix(4) ?? ""))
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))

                    Text(filme.title)
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.white)
                        .lineLimit(2)
                }
                .padding(10)
            }
            .frame(width: 140, height: 220)
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
        }
        .buttonStyle(.plain)
    }
}
