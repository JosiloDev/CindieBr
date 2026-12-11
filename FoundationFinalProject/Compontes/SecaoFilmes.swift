//
//  SecaoFilmes.swift
//  FoundationFinalProject
//
//  Created by Found on 01/12/26.
//


import SwiftUI

struct SecaoFilmes: View {

    let titulo: String
    let filmes: [MovieDTO]

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text(titulo)
                .font(.title2)
                .bold()
                .foregroundColor(.white)
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {

                HStack(spacing: 14) {

                    ForEach(filmes) { filme in
                        CardFilme(filme: filme)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

