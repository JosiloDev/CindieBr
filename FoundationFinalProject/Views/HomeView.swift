import SwiftUI

struct HomeView: View {

    @StateObject private var filmesVM = FilmesHomeViewModel()
    @State private var pesquisa = ""

    let gradienteRoxo = LinearGradient(
        colors: [
            Color(red: 0.65, green: 0.35, blue: 0.98),
            Color(red: 0.45, green: 0.15, blue: 0.85)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Junta todos os filmes sem repetir IDs
    private var todosFilmes: [MovieDTO] {

        var resultado: [MovieDTO] = []
        var idsEncontrados = Set<Int>()

        let filmes = filmesVM.populares
            + filmesVM.recentes
            + filmesVM.emAlta

        for filme in filmes {
            if idsEncontrados.insert(filme.id).inserted {
                resultado.append(filme)
            }
        }

        return resultado
    }

    // Filtra os filmes pelo título
    private var filmesFiltrados: [MovieDTO] {

        let texto = pesquisa.trimmingCharacters(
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

                        // BARRA DE PESQUISA
                        NavigationLink {

                            SearchView(textoBusca: $pesquisa)

                        } label: {

                            HStack(spacing: 10) {

                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.gray)

                                Text(
                                    pesquisa.isEmpty
                                    ? "Pesquisar filmes..."
                                    : pesquisa
                                )
                                .foregroundColor(
                                    pesquisa.isEmpty ? .gray : .white
                                )

                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .padding(.horizontal)
                        }
                        .buttonStyle(.plain)

                        // CARREGAMENTO
                        if filmesVM.carregando && todosFilmes.isEmpty {

                            ProgressView("Carregando filmes...")
                                .tint(.purple)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 40)

                        }

                        // ERRO
                        else if let erro = filmesVM.erro,
                                  todosFilmes.isEmpty {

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

                        // PESQUISA
                        else if !pesquisa.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty {

                            if filmesFiltrados.isEmpty {

                                VStack(spacing: 10) {

                                    Image(systemName: "film")
                                        .font(.largeTitle)
                                        .foregroundColor(.purple)

                                    Text("Nenhum filme encontrado")
                                        .font(.headline)
                                        .foregroundColor(.white)

                                    Text("Tente pesquisar outro título.")
                                        .foregroundColor(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.top, 40)

                            } else {

                                SecaoFilmes(
                                    titulo: "Resultados da pesquisa",
                                    filmes: filmesFiltrados
                                )
                            }

                        }

                        // TELA INICIAL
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

            // Não faz uma nova requisição se os filmes já estiverem carregados
            guard filmesVM.populares.isEmpty &&
                  filmesVM.recentes.isEmpty &&
                  filmesVM.emAlta.isEmpty else {
                return
            }

            await filmesVM.carregarFilmes()
        }
    }
}

#Preview {
    HomeView()
}
