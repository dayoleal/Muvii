//
//  YearSlider.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

struct YearSlider: View {
    @Binding var filters: SearchFilters
    private let currentYear = Calendar.current.component(.year, from: Date())
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Ano mínimo")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text(String(filters.minYear))
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.accentColor)
            }
            
            Slider(
                value: Binding(
                    get: { Double(filters.minYear) },
                    set: { filters.minYear = Int($0) }
                ),
                in: 1900...Double(currentYear),
                step: 1
            )
            .accentColor(.accentColor)
            
            Divider()
            
            HStack {
                Text("Ano máximo")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text(String(filters.maxYear))
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.accentColor)
            }
            
            Slider(
                value: Binding(
                    get: { Double(filters.maxYear) },
                    set: { filters.maxYear = Int($0) }
                ),
                in: 1900...Double(currentYear),
                step: 1
            )
            .accentColor(.accentColor)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    struct FiltersPreviewWrapper: View {
        @State private var mockFilters = SearchFilters()
        
        var body: some View {
            YearSlider(
                filters: $mockFilters,
            )
        }
    }
    
    return FiltersPreviewWrapper()
}
