

import SwiftUI

struct CategoryMoviesView: View {

    let categoriaTitulo: String
    let genreId: Int
    let filmes: [MovieDTO]

    @State private var textoBusca = ""

    private var filmesFiltrados: [MovieDTO] {

        filmes.filter { filme in

            let pertenceAoGenero = filme.genreIds.contains(genreId)

            let correspondePesquisa = textoBusca.isEmpty ||
                filme.title.localizedCaseInsensitiveContains(textoBusca)

            return pertenceAoGenero && correspondePesquisa
        }
    }

    var body: some View {

        GeometryReader { geometry in

            let espacamento: CGFloat = 14
            let margemHorizontal: CGFloat = 20
            let quantidadeColunas: CGFloat = 3

            // Desconta as margens e os espaços entre os cards
            let larguraDisponivel = geometry.size.width
                - (margemHorizontal * 2)
                - (espacamento * 2)

            let larguraCard = larguraDisponivel / quantidadeColunas

            ZStack {

                Color.black
                    .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 20) {

                    // TÍTULO DA CATEGORIA
                    Text(categoriaTitulo)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    // PESQUISA NA CATEGORIA
                    TextField(
                        "Buscar nesta categoria...",
                        text: $textoBusca
                    )
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        Color(.darkGray).opacity(0.5)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 14)
                    )
                    .foregroundColor(.white)

                    // GRADE DE FILMES
                    ScrollView(.vertical, showsIndicators: false) {

                        if filmesFiltrados.isEmpty {

                            Text("Nenhum filme encontrado nesta categoria.")
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 30)

                        } else {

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
                            .frame(maxWidth: .infinity)
                            .padding(.bottom, 20)
                        }
                    }
                }
                .padding(.horizontal, margemHorizontal)
                .padding(.top, 20)
            }
        }

        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.black, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)

        .preferredColorScheme(.dark)
    }
}
