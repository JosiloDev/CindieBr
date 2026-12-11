//
//  BarraPesquisa.swift
//  FoundationFinalProject
//
//  Created by Found on 01/12/26.
//

import SwiftUI

struct BarraPesquisa: View {

    @Binding var texto: String

    var body: some View {

        HStack(spacing: 10) {

            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.7))

            TextField("Pesquisar filmes...", text: $texto)
                .foregroundColor(.white)
                .tint(.purple)

            if !texto.isEmpty {

                Button {
                    texto = ""
                } label: {

                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal)
    }
}
