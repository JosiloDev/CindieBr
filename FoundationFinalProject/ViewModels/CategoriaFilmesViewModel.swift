
import Foundation
import Combine

@MainActor
class CategoriaFilmesViewModel: ObservableObject {

    @Published var filmes: [MovieDTO] = []
    @Published var carregando = false
    @Published var erro: String?

    private let baseURL = "https://api.themoviedb.org/3"
    private let apiKey = "3203e8a89f3680d3a63c58f07c57c7e6"

    private var paginaAtual = 0
    private var totalPaginas = 1
    private var generoAtual: Int?
    private var paginaEmCarregamento: Int?

    func carregarFilmes(genreId: Int) async {
        if generoAtual == genreId && !filmes.isEmpty {
            return
        }

        generoAtual = genreId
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
              let genero = generoAtual else {
            return
        }

        let proximaPagina = paginaAtual + 1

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
                string: "\(baseURL)/discover/movie"
            ) else {
                throw URLError(.badURL)
            }

            componentes.queryItems = [
                URLQueryItem(name: "api_key", value: apiKey),
                URLQueryItem(name: "with_genres", value: "\(genero)"),
                URLQueryItem(name: "language", value: "pt-BR"),
                URLQueryItem(name: "sort_by", value: "popularity.desc"),
                URLQueryItem(name: "page", value: "\(proximaPagina)")
            ]

            guard let url = componentes.url else {
                throw URLError(.badURL)
            }

            let (dados, resposta) = try await URLSession.shared.data(
                from: url
            )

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

            print("Página carregada: \(paginaAtual)")
            print("Total de páginas: \(totalPaginas)")
            print("Total de filmes: \(filmes.count)")

        } catch {
            erro = "Não foi possível carregar mais filmes."
            print("Erro ao carregar categoria: \(error)")
        }
    }
}
