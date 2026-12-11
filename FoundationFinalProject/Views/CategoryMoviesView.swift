
import SwiftUI

struct CategoryMoviesView: View {

    let categoriaTitulo: String
    let genreId: Int

    @State private var textoBusca = ""

    @StateObject private var categoriaVM = CategoriaFilmesViewModel()

    private var filmesFiltrados: [MovieDTO] {
        let texto = textoBusca.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if texto.isEmpty {
            return categoriaVM.filmes
        }

        return categoriaVM.filmes.filter {
            $0.title.localizedCaseInsensitiveContains(texto)
        }
    }

    var body: some View {
        GeometryReader { geometry in

            let espacamento: CGFloat = 14
            let margemHorizontal: CGFloat = 20
            let quantidadeColunas: CGFloat = 3

            let larguraDisponivel = geometry.size.width
                - (margemHorizontal * 2)
                - (espacamento * 2)

            let larguraCard = larguraDisponivel / quantidadeColunas

            ZStack {
                Color.black
                    .ignoresSafeArea()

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
                    .frame(maxWidth: .infinity)
                    .background(
                        Color(.darkGray).opacity(0.5)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 14)
                    )
                    .foregroundColor(.white)

                    ScrollView(.vertical, showsIndicators: false) {

                        if categoriaVM.filmes.isEmpty &&
                            categoriaVM.carregando {

                            ProgressView("Carregando filmes...")
                                .tint(.purple)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)

                        } else if let erro = categoriaVM.erro,
                                  categoriaVM.filmes.isEmpty {

                            Text(erro)
                                .foregroundColor(.red)

                        } else if filmesFiltrados.isEmpty {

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
                                    .onAppear {
                                        let texto = textoBusca.trimmingCharacters(
                                            in: .whitespacesAndNewlines
                                        )

                                        if texto.isEmpty,
                                           filme.id == categoriaVM.filmes.last?.id {

                                            Task {
                                                await categoriaVM.carregarProximaPagina()
                                            }
                                        }
                                    }
                                }
                            }

                            if categoriaVM.carregando {
                                ProgressView("Carregando mais filmes...")
                                    .tint(.purple)
                                    .foregroundColor(.white)
                                    .padding()
                            }

                            if let erro = categoriaVM.erro {
                                Text(erro)
                                    .foregroundColor(.red)
                                    .padding()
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
            .task {
                await categoriaVM.carregarFilmes(genreId: genreId)
            }
            .preferredColorScheme(.dark)
        }
    }
}
