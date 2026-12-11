
import Foundation
import Combine

@MainActor
class BuscaViewModel: ObservableObject {

    @Published var filmes: [MovieDTO] = []
    @Published var carregando = false
    @Published var erro: String?

    private let baseURL = "https://api.themoviedb.org/3"
    private let apiKey = "3203e8a89f3680d3a63c58f07c57c7e6"

    private var paginaAtual = 0
    private var totalPaginas = 1
    private var textoAtual = ""
    private var paginaEmCarregamento: Int?

    func buscarFilmes(texto: String) async {

        let busca = texto.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !busca.isEmpty else {
            textoAtual = ""
            paginaAtual = 0
            totalPaginas = 1
            filmes = []
            erro = nil
            return
        }

        // Evita reiniciar a pesquisa para o mesmo texto
        guard busca != textoAtual else {
            return
        }

        textoAtual = busca
        paginaAtual = 0
        totalPaginas = 1
        paginaEmCarregamento = nil
        filmes = []
        erro = nil

        await carregarProximaPagina()
    }

    func carregarProximaPagina() async {

        guard !carregando,
              paginaAtual < totalPaginas,
              !textoAtual.isEmpty else {
            return
        }

        let proximaPagina = paginaAtual + 1
        let busca = textoAtual

        guard paginaEmCarregamento != proximaPagina else {
            return
        }

        paginaEmCarregamento = proximaPagina
        carregando = true
        erro = nil

        defer {
            carregando = false
            paginaEmCarregamento = nil
        }

        do {

            guard var componentes = URLComponents(
                string: "\(baseURL)/search/movie"
            ) else {
                throw URLError(.badURL)
            }

            componentes.queryItems = [
                URLQueryItem(name: "api_key", value: apiKey),
                URLQueryItem(name: "query", value: busca),
                URLQueryItem(name: "language", value: "pt-BR"),
                URLQueryItem(name: "include_adult", value: "false"),
                URLQueryItem(name: "page", value: "\(proximaPagina)")
            ]

            guard let url = componentes.url else {
                throw URLError(.badURL)
            }

            let (dados, resposta) = try await URLSession.shared.data(
                from: url
            )

            // Evita adicionar resultados de uma pesquisa antiga
            guard busca == textoAtual else {
                return
            }

            guard let respostaHTTP = resposta as? HTTPURLResponse,
                  (200...299).contains(respostaHTTP.statusCode) else {
                throw URLError(.badServerResponse)
            }

            let resultado = try JSONDecoder().decode(
                MovieResponse.self,
                from: dados
            )

            let idsExistentes = Set(filmes.map { $0.id })

            let filmesNovos = resultado.allMovies.filter {
                !idsExistentes.contains($0.id)
            }

            filmes.append(contentsOf: filmesNovos)

            paginaAtual = proximaPagina
            totalPaginas = resultado.totalPages ?? paginaAtual

            print("Busca: \(busca)")
            print("Página carregada: \(paginaAtual)")
            print("Total de filmes: \(filmes.count)")

        } catch {

            if busca == textoAtual {
                erro = "Não foi possível buscar mais filmes."
            }

            print("Erro na busca: \(error)")
        }
    }
}
