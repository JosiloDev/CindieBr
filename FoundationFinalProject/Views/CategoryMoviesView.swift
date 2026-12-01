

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
            let quantidadeColunas: CGFloat = 3
            let larguraCard = (
                geometry.size.width - espacamento * 2
            ) / quantidadeColunas

            ZStack {
                Color.black.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 20) {

                    Text(categoriaTitulo)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    TextField(
                        "Buscar nesta categoria...",
                        text: $textoBusca
                    )
                    .padding()
                    .background(Color(.darkGray).opacity(0.5))
                    .cornerRadius(12)
                    .foregroundColor(.white)

                    ScrollView {

                        if filmesFiltrados.isEmpty {

                            Text("Nenhum filme encontrado nesta categoria.")
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 30)

                        } else {

                            LazyVGrid(
                                columns: [
                                    GridItem(.fixed(larguraCard), spacing: espacamento),
                                    GridItem(.fixed(larguraCard), spacing: espacamento),
                                    GridItem(.fixed(larguraCard), spacing: espacamento)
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
                            .padding(.vertical, 10)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.black, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .preferredColorScheme(.dark)
    }
}
