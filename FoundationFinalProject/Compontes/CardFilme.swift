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

    private var larguraCard: CGFloat {
        largura ?? 140
    }

    private let alturaCard: CGFloat = 220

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

                // IMAGEM DO FILME
                AsyncImage(url: posterURL) { image in

                    image
                        .resizable()
                        .scaledToFill()
                        .frame(
                            width: larguraCard,
                            height: alturaCard
                        )
                        .clipped()

                } placeholder: {

                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay {
                            ProgressView()
                                .tint(.white)
                        }
                }

                // FAIXA INFERIOR COM EFEITO DESFOCADO
                VStack(alignment: .leading, spacing: 4) {

                    Text(
                        String(filme.releaseDate?.prefix(4) ?? "")
                    )
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.8))

                    Text(filme.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .fixedSize(
                            horizontal: false,
                            vertical: true
                        )
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                }
                .padding(10)
                .frame(
                    width: larguraCard,
                    alignment: .leading
                )
                .frame(minHeight: 65)
                .background {

                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .environment(\.colorScheme, .dark)
                        .overlay {
                            Color.black.opacity(0.45)
                        }
                }
            }
            .frame(
                width: larguraCard,
                height: alturaCard
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 20)
            )
        }
        .buttonStyle(.plain)
    }
}
