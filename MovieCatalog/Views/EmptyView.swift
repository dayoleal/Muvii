//
//  EmptyView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A view displayed when a search or filter query returns no results.
struct EmptyView: View {
    var body: some View {
        VStack (spacing: 30){
            Image(systemName: "film.stack")
                .font(.largeTitle)
                .foregroundStyle(.gray)
            
            Text("Nenhum Filme Encontrado")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundStyle(.gray)
            
            Text("Tente ajustar seus filtros ou pesquisar por um título diferente")
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 55)
        }
    }
}

#Preview {
    EmptyView()
}
