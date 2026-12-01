
import Foundation
import Combine

@MainActor
class BuscaViewModel: ObservableObject {

    @Published var filmes: [MovieDTO] = []
    @Published var carregando = false
    @Published var erro: String?

    private let baseURL = "https://api.themoviedb.org/3"
    private let apiKey = "3203e8a89f3680d3a63c58f07c57c7e6"

    func buscarFilmes(texto: String) async {

        let busca = texto.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !busca.isEmpty else {
            filmes = []
            erro = nil
            return
        }

        carregando = true
        erro = nil

        defer {
            carregando = false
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
                URLQueryItem(name: "include_adult", value: "false")
            ]

            guard let url = componentes.url else {
                throw URLError(.badURL)
            }

            let (dados, resposta) = try await URLSession.shared.data(from: url)

            guard let respostaHTTP = resposta as? HTTPURLResponse,
                  (200...299).contains(respostaHTTP.statusCode) else {
                throw URLError(.badServerResponse)
            }

            let resultado = try JSONDecoder().decode(
                MovieResponse.self,
                from: dados
            )

            filmes = resultado.allMovies

        } catch {
            filmes = []
            erro = "Não foi possível buscar os filmes."
            print("Erro na busca: \(error)")
        }
    }
}

