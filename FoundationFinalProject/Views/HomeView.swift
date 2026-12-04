import SwiftUI

struct HomeView: View {

    @StateObject private var filmesVM = FilmesHomeViewModel()

    // Usado só para abrir/alimentar a SearchView.
    // A Home NÃO filtra mais nada com esse texto.
    @State private var pesquisa = ""

    let gradienteRoxo = LinearGradient(
        colors: [
            Color(red: 0.65, green: 0.35, blue: 0.98),
            Color(red: 0.45, green: 0.15, blue: 0.85)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    private var semFilmes: Bool {
        filmesVM.populares.isEmpty &&
        filmesVM.recentes.isEmpty &&
        filmesVM.emAlta.isEmpty
    }

    var body: some View {

        NavigationStack {

            ZStack {

                Color.black
                    .ignoresSafeArea()

                ScrollView {

                    VStack(alignment: .leading, spacing: 24) {

                        // LOGO
                        HStack(spacing: 4) {

                            Image(systemName: "play.rectangle.fill")
                                .font(.title2)
                                .foregroundStyle(gradienteRoxo)

                            Text("Lumia")
                                .font(.title)
                                .bold()
                                .foregroundStyle(gradienteRoxo)
                        }
                        .padding(.horizontal)

                        // BARRA DE PESQUISA (abre a SearchView)
                        NavigationLink {

                            SearchView(textoBusca: $pesquisa)

                        } label: {

                            HStack(spacing: 10) {

                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.gray)

                                Text("Pesquisar filmes...")
                                    .foregroundColor(.gray)

                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .padding(.horizontal)
                        }
                        .buttonStyle(.plain)

                        // CARREGAMENTO
                        if filmesVM.carregando && semFilmes {

                            ProgressView("Carregando filmes...")
                                .tint(.purple)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 40)

                        }

                        // ERRO
                        else if let erro = filmesVM.erro, semFilmes {

                            VStack(spacing: 12) {

                                Text("Não foi possível carregar os filmes.")
                                    .foregroundColor(.white)

                                Text(erro)
                                    .font(.caption)
                                    .foregroundColor(.gray)

                                Button("Tentar novamente") {
                                    Task {
                                        await filmesVM.carregarFilmes()
                                    }
                                }
                                .tint(.purple)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()

                        }

                        // TELA INICIAL (sempre a mesma, nunca é trocada pela pesquisa)
                        else {

                            SecaoFilmes(
                                titulo: "Populares",
                                filmes: filmesVM.populares
                            )

                            SecaoFilmes(
                                titulo: "Recentes",
                                filmes: filmesVM.recentes
                            )

                            SecaoFilmes(
                                titulo: "Em alta",
                                filmes: filmesVM.emAlta
                            )
                        }
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {

            // Não faz nova requisição se os filmes já estiverem carregados
            guard semFilmes else { return }

            await filmesVM.carregarFilmes()
        }
    }
}

#Preview {
    HomeView()
}
