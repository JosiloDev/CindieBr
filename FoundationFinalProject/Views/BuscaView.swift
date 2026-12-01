//
//  BuscaView.swift
//  FoundationFinalProject
//
//  Created by Found on 27/11/26.
//


import SwiftUI

struct Genero: Identifiable {

    let nome: String
    let genreId: Int

    var id: Int {
        genreId
    }
}

struct SearchView: View {

    @Binding var textoBusca: String

    @StateObject private var filmesVM = FilmesHomeViewModel()

    let sugestoes: [Genero] = [
        Genero(nome: "Romance", genreId: 10749),
        Genero(nome: "Drama", genreId: 18),
        Genero(nome: "Ação", genreId: 28),
        Genero(nome: "Terror", genreId: 27),
        Genero(nome: "Suspense", genreId: 53),
        Genero(nome: "Comédia", genreId: 35)
    ]

    private var todosFilmes: [MovieDTO] {

        var resultado: [MovieDTO] = []
        var ids = Set<Int>()

        let filmes = filmesVM.populares
            + filmesVM.recentes
            + filmesVM.emAlta

        for filme in filmes {
            if ids.insert(filme.id).inserted {
                resultado.append(filme)
            }
        }

        return resultado
    }

    private var filmesFiltrados: [MovieDTO] {

        let texto = textoBusca.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if texto.isEmpty {
            return []
        }

        return todosFilmes.filter {
            $0.title.localizedCaseInsensitiveContains(texto)
        }
    }

    var body: some View {

        ZStack {

            Color.black.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {

                Text("Buscar")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)

                // BARRA DE PESQUISA

                HStack(spacing: 8) {

                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)

                    TextField(
                        "",
                        text: $textoBusca,
                        prompt: Text("Pesquisar filmes...")
                            .foregroundColor(.gray)
                    )
                    .foregroundColor(.white)
                    .tint(.purple)

                    if !textoBusca.isEmpty {

                        Button {
                            textoBusca = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(white: 0.12))
                .clipShape(Capsule())

                // RESULTADOS DOS FILMES

                if !textoBusca.trimmingCharacters(
                    in: .whitespacesAndNewlines
                ).isEmpty {

                    Text("Resultados dos filmes")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)

                    if filmesVM.carregando && todosFilmes.isEmpty {

                        ProgressView("Carregando filmes...")
                            .tint(.purple)
                            .foregroundColor(.white)

                    } else if filmesFiltrados.isEmpty {

                        Text("Nenhum filme encontrado.")
                            .foregroundColor(.gray)
                            .padding(.vertical, 10)

                    } else {

                        ScrollView {

                            LazyVGrid(
                                columns: [
                                    GridItem(.flexible()),
                                    GridItem(.flexible()),
                                    GridItem(.flexible())
                                ],
                                spacing: 14
                            ) {

                                ForEach(filmesFiltrados) { filme in
                                    CardFilme(filme: filme)
                                }
                            }
                        }

                    }

                } else {

                    // GÊNEROS

                    Text("Sugestões")
                        .font(.title)
                        .bold()
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.65, green: 0.35, blue: 0.98),
                                    Color(red: 0.45, green: 0.15, blue: 0.85)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    VStack(spacing: 0) {

                        ForEach(sugestoes) { genero in

                            NavigationLink {

                                CategoryMoviesView(
                                    categoriaTitulo: genero.nome,
                                    genreId: genero.genreId,
                                    filmes: todosFilmes
                                )

                            } label: {

                                HStack {

                                    Text(genero.nome)
                                        .font(.system(size: 25))
                                        .foregroundColor(.white)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                            }
                            .buttonStyle(.plain)

                            if genero.id != sugestoes.last?.id {

                                Divider()
                                    .background(Color.white.opacity(0.6))
                                    .padding(.horizontal, 16)
                            }
                        }
                    }
                    .background(Color(white: 0.11))
                    .cornerRadius(16)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
        }
        .task {
            await filmesVM.carregarFilmes()
        }
        .preferredColorScheme(.dark)
    }
}
