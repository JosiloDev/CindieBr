
import SwiftUI

struct CategoryMoviesView: View {

    let categoriaTitulo: String
    let genreId: Int
    let filmes: [MovieDTO]

    @State private var textoBusca = ""

    // Configuração das colunas

    let colunas = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    // Filtra os filmes pelo gênero e pelo título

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

            VStack(alignment: .leading, spacing: 16) {

                // TÍTULO DA CATEGORIA

                Text(categoriaTitulo)
                    .font(.largeTitle)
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
                    .padding(.horizontal, 20)
                    .padding(.top, 10)

                // BARRA DE PESQUISA

                HStack(spacing: 8) {

                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)

                    TextField(
                        "",
                        text: $textoBusca,
                        prompt: Text("Pesquisar filmes")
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
                .frame(height: 42)
                .background(Color(white: 0.12))
                .clipShape(Capsule())
                .padding(.horizontal, 20)

                // GRADE DE FILMES

                ScrollView(showsIndicators: false) {

                    if filmesFiltrados.isEmpty {

                        VStack(spacing: 12) {

                            Image(systemName: "film")
                                .font(.system(size: 40))
                                .foregroundColor(.purple)

                            Text("Nenhum filme encontrado")
                                .font(.headline)
                                .foregroundColor(.white)

                            Text("Não encontramos filmes para essa categoria.")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 70)

                    } else {

                        LazyVGrid(
                            columns: colunas,
                            spacing: 14
                        ) {

                            ForEach(filmesFiltrados) { filme in

                                CardFilme(filme: filme)
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.top, 14)
                        .padding(.bottom, 20)
                    }
                }
                .frame(maxHeight: .infinity)
            }
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.black, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .preferredColorScheme(.dark)
    }
}
