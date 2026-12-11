import SwiftUI

struct Genero: Identifiable {

    let nome: String
    let genreId: Int

    var id: Int { genreId }
}

struct SearchView: View {

    @Environment(\.dismiss) private var dismiss

    @Binding var textoBusca: String

    @StateObject private var buscaVM = BuscaViewModel()

    let gradienteRoxo = LinearGradient(
        colors: [
            Color(red: 0.65, green: 0.35, blue: 0.98),
            Color(red: 0.45, green: 0.15, blue: 0.85)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    let sugestoes: [Genero] = [
        Genero(nome: "Romance", genreId: 10749),
        Genero(nome: "Drama", genreId: 18),
        Genero(nome: "Ação", genreId: 28),
        Genero(nome: "Terror", genreId: 27),
        Genero(nome: "Suspense", genreId: 53),
        Genero(nome: "Comédia", genreId: 35)
    ]

    var body: some View {

        ZStack {

            Color.black
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {

                // TÍTULO
                Text("Buscar")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(gradienteRoxo)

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

                    if buscaVM.carregando && buscaVM.filmes.isEmpty {

                        ProgressView("Buscando filmes...")
                            .tint(.purple)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)

                    } else if let erro = buscaVM.erro,
                              buscaVM.filmes.isEmpty {

                        Text(erro)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 20)

                    } else if buscaVM.filmes.isEmpty {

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

                            ScrollView(
                                .vertical,
                                showsIndicators: false
                            ) {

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

                                    ForEach(buscaVM.filmes) { filme in

                                        CardFilme(
                                            filme: filme,
                                            largura: larguraCard
                                        )
                                        .onAppear {

                                            if filme.id == buscaVM.filmes.last?.id {
                                                Task {
                                                    await buscaVM.carregarProximaPagina()
                                                }
                                            }
                                        }
                                    }
                                }
                                .padding(.bottom, 20)
                            }
                        }
                    }

                } else {

                    // SUGESTÕES
                    ScrollView(
                        .vertical,
                        showsIndicators: false
                    ) {

                        VStack(alignment: .leading, spacing: 12) {

                            Text("Sugestões")
                                .font(.headline)
                                .foregroundColor(.white)

                            ForEach(sugestoes) { genero in

                                NavigationLink {

                                    CategoryMoviesView(
                                        categoriaTitulo: genero.nome,
                                        genreId: genero.genreId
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

        .preferredColorScheme(.dark)

        // PESQUISA COM PEQUENO INTERVALO
        .task(id: textoBusca) {

            let texto = textoBusca

            guard !texto.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty else {

                await buscaVM.buscarFilmes(texto: "")
                return
            }

            do {

                try await Task.sleep(
                    nanoseconds: 350_000_000
                )

            } catch {
                return
            }

            guard !Task.isCancelled else {
                return
            }

            await buscaVM.buscarFilmes(texto: texto)
        }
    }
}
