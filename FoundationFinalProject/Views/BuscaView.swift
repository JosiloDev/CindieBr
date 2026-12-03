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

    @Environment(\.dismiss) private var dismiss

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

    var body: some View {

        ZStack {
            Color.black.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {

                // TÍTULO
                Text("Buscar")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                // BARRA DE PESQUISA
                TextField("Buscar filmes...", text: $textoBusca)
                    .padding()
                    .background(Color(.darkGray).opacity(0.5))
                    .cornerRadius(14)
                    .foregroundColor(.white)

                // RESULTADOS
                if !textoBusca.trimmingCharacters(
                    in: .whitespacesAndNewlines
                ).isEmpty {

                    Text("Resultados dos filmes")
                        .font(.headline)
                        .foregroundColor(.white)

                    if filmesVM.carregando && todosFilmes.isEmpty {

                        ProgressView("Carregando filmes...")
                            .tint(.purple)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)

                    } else if filmesFiltrados.isEmpty {

                        Text("Nenhum filme encontrado.")
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 20)

                    } else {

                        // GRADE COM ROLAGEM VERTICAL
                        GeometryReader { geometry in

                            let espacamento: CGFloat = 14

                            let larguraCard = (
                                geometry.size.width -
                                espacamento * 2
                            ) / 3

                            ScrollView(.vertical, showsIndicators: false) {

                                LazyVGrid(
                                    columns: [
                                        GridItem(
                                            .fixed(larguraCard),
                                            spacing: espacamento
                                        ),
                                        GridItem(
                                            .fixed(larguraCard),
                                            spacing: espacamento
                                        ),
                                        GridItem(
                                            .fixed(larguraCard),
                                            spacing: espacamento
                                        )
                                    ],
                                    spacing: espacamento
                                ) {

                                    ForEach(filmesFiltrados) { filme in

                                        CardFilme(
                                            filme: filme,
                                            largura: larguraCard
                                        )
                                    }
                                }
                                .padding(.bottom, 20)
                            }
                        }
                    }

                } else {

                    // SUGESTÕES
                    ScrollView(.vertical, showsIndicators: false) {

                        VStack(alignment: .leading, spacing: 12) {

                            Text("Sugestões")
                                .font(.headline)
                                .foregroundColor(.white)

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
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }

        // BOTÃO VOLTAR
        .navigationBarBackButtonHidden(true)

        .toolbar {
            ToolbarItem(placement: .topBarLeading) {

                Button {
                    textoBusca = ""
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(12)
                        .background(
                            Color.white.opacity(0.10)
                        )
                        .clipShape(Circle())
                }
            }
        }

        .toolbarBackground(.black, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)

        .task {
            await filmesVM.carregarFilmes()
        }

        .preferredColorScheme(.dark)
    }
}
