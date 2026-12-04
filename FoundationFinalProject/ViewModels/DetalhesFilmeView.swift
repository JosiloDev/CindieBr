
//
//  DetalhesFilmeView.swift
//  FoundationFinalProject
//
//  Created by Found on 01/12/26.
//

import SwiftUI

struct DetalhesFilmeView: View {

    let gradienteRoxo = LinearGradient(
        colors: [
            Color(red: 0.65, green: 0.35, blue: 0.98),
            Color(red: 0.45, green: 0.15, blue: 0.85)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    let filme: MovieDTO

    @Environment(\.dismiss) private var dismiss
    @State private var sinopseExpandida = false

    // MARK: - Dados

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
        guard let caminho = filme.posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(caminho)")
    }

    private var nomesGeneros: String {
        let nomes = filme.genreIds.compactMap { generos[$0] }
        return nomes.isEmpty
            ? "Gênero não informado"
            : nomes.joined(separator: ", ")
    }

    /// A API devolve nota de 0 a 10; o protótipo mostra de 0 a 5.
    private var notaFormatada: String {
        String(format: "%.1f", filme.voteAverage / 2)
            .replacingOccurrences(of: ".", with: ",")
    }

    /// Filmes ainda sem votos vêm da API com nota 0.
    private var temAvaliacao: Bool {
        filme.voteAverage > 0
    }

    /// O MovieDTO não tem diretor, então uso o ano de lançamento
    /// no lugar do "Christopher Nolan" do protótipo.
    private var subtitulo: String {
        guard let data = filme.releaseDate, !data.isEmpty else {
            return "Data não informada"
        }
        let partes = data.split(separator: "-")
        guard partes.count == 3 else { return data }
        return "\(partes[2])/\(partes[1])/\(partes[0])"
    }

    private let limiteCaracteres = 180

    // MARK: - Cores

    // O roxo vem da variável `gradienteRoxo` que já existe no app.
    private let rosaBotao = Color(red: 0.96, green: 0.80, blue: 0.97)

    // MARK: - Body

    var body: some View {

        GeometryReader { geo in

            ZStack(alignment: .bottom) {

                Color.black
                    .ignoresSafeArea()

                // Fundo branco fixo na metade de baixo: se a tela rolar
                // até o fim (ou der bounce), continua branco até a borda.
                VStack(spacing: 0) {
                    Spacer()

                    Color.white
                        .frame(height: geo.size.height / 2)
                        .padding(.horizontal, 12)
                }
                .ignoresSafeArea(edges: .bottom)

                ScrollView(showsIndicators: false) {

                    VStack(spacing: 0) {
                        cabecalho
                        sobreOFilme
                    }
                    .padding(.horizontal, 12)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Cabeçalho roxo

    private var cabecalho: some View {

        VStack(spacing: 12) {

            // Pôster
            AsyncImage(url: posterURL) { image in

                image
                    .resizable()
                    .scaledToFill()

            } placeholder: {

                Rectangle()
                    .fill(Color.white.opacity(0.15))
                    .overlay {
                        ProgressView()
                            .tint(.white)
                    }
            }
            .frame(width: 260, height: 365)
            .clipShape(RoundedRectangle(cornerRadius: 2))
            .shadow(color: .black.opacity(0.4), radius: 14, x: 0, y: 8)
            .padding(.top, 70)
            .padding(.bottom, 8)

            // Título
            Text(filme.title)
                .font(.title2)
                .bold()
                .foregroundColor(.white)
                .multilineTextAlignment(.center)

            // Subtítulo
            Text(subtitulo)
                .font(.title3)
                .foregroundColor(.white.opacity(0.85))

            // Nota • Gêneros
            HStack(spacing: 4) {

                if temAvaliacao {
                    Image(systemName: "star.fill")
                        .font(.footnote)

                    Text(notaFormatada)
                } else {
                    Text("Sem avaliações")
                }

                Text("•")

                Text(nomesGeneros)
                    .lineLimit(1)
            }
            .font(.callout)
            .foregroundColor(.white.opacity(0.7))
            .padding(.bottom, 28)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: 36,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: 36
            )
            .fill(gradienteRoxo)
        )
        .overlay(alignment: .top) {
            botoesTopo
        }
    }

    // MARK: - Botões do topo

    private var botoesTopo: some View {

        HStack {

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.black)
                    .frame(width: 47, height: 47)
                    .background(rosaBotao)
                    .clipShape(Circle())
            }

            Spacer()
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
    }

    // MARK: - Sobre o filme

    private var sobreOFilme: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Sobre o filme")
                .font(.headline)
                .foregroundColor(.black)

            sinopseTexto
                .font(.subheadline)
                .lineSpacing(3)
                .onTapGesture {
                    withAnimation(.easeInOut) {
                        sinopseExpandida.toggle()
                    }
                }
        }
        .padding(.horizontal, 44)
        .padding(.top, 26)
        // espaço para a tab bar customizada do app
        .padding(.bottom, 120)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
    }

    private var sinopseTexto: Text {

        let sinopse = filme.overview.isEmpty
            ? "Sinopse não disponível."
            : filme.overview

        let longa = sinopse.count > limiteCaracteres

        // Mostra tudo se a sinopse é curta ou já está expandida
        let corpo: String
        if sinopseExpandida || !longa {
            corpo = sinopse
        } else {
            corpo = String(sinopse.prefix(limiteCaracteres))
                .trimmingCharacters(in: .whitespaces) + "… "
        }

        var texto = AttributedString(corpo)
        texto.foregroundColor = .gray

        // Botão "Ler Mais" / "Ler Menos" em negrito, na mesma linha
        if longa {
            var acao = AttributedString(
                sinopseExpandida ? " Ler Menos" : "Ler Mais"
            )
            acao.inlinePresentationIntent = .stronglyEmphasized
            acao.foregroundColor = .black
            texto.append(acao)
        }

        return Text(texto)
    }
}
