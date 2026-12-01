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

    var id: Int { genreId }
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

        let filmes = filmesVM.populares +
                     filmesVM.recentes +
                     filmesVM.emAlta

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

    private let colunas = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {

                Text("Buscar")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                TextField("Buscar filmes...", text: $textoBusca)
                    .padding()
                    .background(Color(.darkGray).opacity(0.5))
                    .cornerRadius(12)
                    .foregroundColor(.white)

                if !textoBusca.isEmpty {

                    Text("Resultados dos filmes")
                        .font(.headline)
                        .foregroundColor(.white)

                    if filmesVM.carregando && todosFilmes.isEmpty {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity)

                    } else if filmesFiltrados.isEmpty {
                        Text("Nenhum filme encontrado.")
                            .foregroundColor(.gray)
                            .padding(.top, 10)

                    } else {
                        ScrollView {
                            LazyVGrid(
                                columns: colunas,
                                spacing: 20
                            ) {
                                ForEach(filmesFiltrados) { filme in
                                    CardFilme(filme: filme)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                        }
                    }

                } else {

                    Text("Sugestões")
                        .font(.headline)
                        .foregroundColor(.white)

                    VStack(spacing: 12) {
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
                                        .foregroundColor(.white)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(
                                    Color(.darkGray).opacity(0.4)
                                )
                                .cornerRadius(12)
                            }
                        }
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
        .task {
            await filmesVM.carregarFilmes()
        }
        .preferredColorScheme(.dark)
    }
}
