//
//  CardFilme.swift
//  FoundationFinalProject
//
//  Created by Found on 01/12/26.
//

import SwiftUI

struct CardFilme: View {

    let filme: MovieDTO
    var largura: CGFloat? = 140

    private var posterURL: URL? {
        guard let caminho = filme.posterPath else {
            return nil
        }

        return URL(
            string: "https://image.tmdb.org/t/p/w500\(caminho)"
        )
    }

    private var larguraCard: CGFloat {
        largura ?? 140
    }

    var body: some View {

        NavigationLink(
            destination: DetalhesFilmeView(filme: filme)
        ) {

            ZStack(alignment: .bottomLeading) {

                // PÔSTER
                AsyncImage(url: posterURL) { image in

                    image
                        .resizable()
                        .scaledToFill()
                        .frame(
                            width: larguraCard,
                            height: 220
                        )
                        .clipped()

                } placeholder: {

                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(
                            width: larguraCard,
                            height: 220
                        )
                        .overlay {
                            ProgressView()
                                .tint(.white)
                        }
                }

                // GRADIENTE INFERIOR
                LinearGradient(
                    colors: [
                        .clear,
                        .black.opacity(0.65),
                        .black.opacity(0.95)
                    ],
                    startPoint: .center,
                    endPoint: .bottom
                )

                // INFORMAÇÕES DO FILME
                VStack(alignment: .leading, spacing: 4) {

                    Text(
                        String(filme.releaseDate?.prefix(4) ?? "")
                    )
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.8))

                    Text(filme.title)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(3)
                        .minimumScaleFactor(0.75)
                        .fixedSize(
                            horizontal: false,
                            vertical: true
                        )
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                }
                .padding(8)
                .frame(
                    width: larguraCard,
                    alignment: .leading
                )
                .background(
                    LinearGradient(
                        colors: [
                            .clear,
                            .black.opacity(0.85)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .frame(
                width: larguraCard,
                height: 220
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
        }
        .buttonStyle(.plain)
    }
}

