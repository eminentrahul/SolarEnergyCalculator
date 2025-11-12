//
//  LocationSearchBar.swift
//  SolarEnergyCalculator
//
//  Created by Rahul Ravi Prakash on 12/11/25.
//

import Foundation
import SwiftUI
import MapKit

struct LocationSearchBar: View {
    @Binding var region: MKCoordinateRegion
    @Binding var selectedCoordinate: CLLocationCoordinate2D
    @State private var searchText = ""
    @State private var searchResults: [MKMapItem] = []

    var body: some View {
        VStack {
            TextField("Search for a city or location", text: $searchText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
                .onChange(of: searchText) { _ in searchLocations(query: searchText) }

            if !searchResults.isEmpty {
                List(searchResults, id: \.self) { item in
                    Button(action: {
                        if let coordinate = item.placemark.location?.coordinate {
                            region.center = coordinate
                            selectedCoordinate = coordinate
                        }
                        searchResults.removeAll()
                        searchText = item.name ?? ""
                    }) {
                        Text(item.name ?? "")
                            .foregroundColor(.black)
                    }
                }
                .frame(height: min(200, CGFloat(searchResults.count * 44)))
                .listStyle(PlainListStyle())
            }
        }
    }

    private func searchLocations(query: String) {
        guard !query.isEmpty else {
            searchResults.removeAll()
            return
        }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query

        MKLocalSearch(request: request).start { response, _ in
            searchResults = response?.mapItems ?? []
        }
    }
}

extension CLLocationCoordinate2D: Identifiable {
    public var id: String { "\(latitude),\(longitude)" }
}
