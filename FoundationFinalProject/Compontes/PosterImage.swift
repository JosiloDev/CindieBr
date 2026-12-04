//
//  PosterImage.swift
//  FoundationFinalProject
//
//  Created by Foundation on 04/12/26.
//

import Foundation
import SwiftUI
import UIKit

// Cache em memória compartilhado: mesmo que o card seja destruído e
// recriado, o pôster volta instantaneamente sem novo download.
final class ImageCache {
    static let shared = NSCache<NSURL, UIImage>()
}

struct PosterImage<Placeholder: View>: View {

    let url: URL
    @ViewBuilder var placeholder: () -> Placeholder

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder()
            }
        }
        .task(id: url) {
            await carregar()
        }
    }

    private func carregar() async {

        if let cache = ImageCache.shared.object(forKey: url as NSURL) {
            image = cache
            return
        }

        // Tenta até 3 vezes (cancelamentos e falhas de rede passageiras)
        for tentativa in 1...3 {

            if Task.isCancelled { return }

            do {
                let (dados, resposta) = try await URLSession.shared.data(from: url)

                guard let http = resposta as? HTTPURLResponse,
                      (200...299).contains(http.statusCode),
                      let ui = UIImage(data: dados) else {
                    throw URLError(.badServerResponse)
                }

                ImageCache.shared.setObject(ui, forKey: url as NSURL)
                image = ui
                return

            } catch is CancellationError {
                return
            } catch let erro as URLError where erro.code == .cancelled {
                return
            } catch {
                try? await Task.sleep(nanoseconds: UInt64(tentativa) * 400_000_000)
            }
        }
    }
}
