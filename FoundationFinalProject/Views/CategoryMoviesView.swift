

import SwiftUI

struct CategoryMoviesView: View {

    let categoriaTitulo: String
    let genreId: Int
    let filmes: [MovieDTO]

    @State private var textoBusca = ""

    private let colunas = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    private var filmesFiltrados: [MovieDTO] {
        filmes.filter { filme in

            let pertenceAoGenero = filme.genreIds.contains(genreId)

            let correspondePesquisa = textoBusca.isEmpty ||
                filme.title.localizedCaseInsensitiveContains(textoBusca)

            return pertenceAoGenero && correspondePesquisa
        }
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {

                Text(categoriaTitulo)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                TextField("Buscar nesta categoria...", text: $textoBusca)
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
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.black, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .preferredColorScheme(.dark)
    }
}
