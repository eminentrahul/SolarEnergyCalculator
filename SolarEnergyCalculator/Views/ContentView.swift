//
//  ContentView.swift
//  SolarEnergyCalculator
//
//  Created by Rahul Ravi Prakash on 12/11/25.
//

import SwiftUI
import MapKit
import Charts

struct ContentView: View {
    @StateObject private var viewModel = SolarEnergyViewModel()
    @State private var panelAreaInput: String = "1.5"
    @State private var efficiencyInput: String = "18" // %

    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090),
        span: MKCoordinateSpan(latitudeDelta: 5, longitudeDelta: 5)
    )
    @State private var selectedCoordinate = CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090)

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Solar Energy Calculator")
                    .font(.largeTitle)
                    .bold()

                HStack {
                    TextField("Panel Area (m²)", text: $panelAreaInput)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    TextField("Efficiency (%)", text: $efficiencyInput)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding(.horizontal)

                LocationSearchBar(region: $region, selectedCoordinate: $selectedCoordinate)

                Text("Select Location on Map")
                    .font(.headline)
                Map(coordinateRegion: $region, annotationItems: [selectedCoordinate]) { coord in
                    MapPin(coordinate: coord)
                }
                .frame(height: 300)
                .cornerRadius(12)
                .onTapGesture {
                    selectedCoordinate = region.center
                }

                HStack {
                    Button("Daily Energy") {
                        updatePanelSettings()
                        viewModel.calculateDailyEnergy(latitude: selectedCoordinate.latitude,
                                                       longitude: selectedCoordinate.longitude)
                    }
                    .buttonStyle(FilledButtonStyle())

                    Button("Weekly Energy") {
                        updatePanelSettings()
                        viewModel.calculateWeeklyEnergy(latitude: selectedCoordinate.latitude,
                                                        longitude: selectedCoordinate.longitude)
                    }
                    .buttonStyle(FilledButtonStyle())
                }

                if viewModel.isLoading { ProgressView() }

                if let energy = viewModel.dailyEnergy {
                    DailyEnergyView(energy: energy)
                }

                if !viewModel.weeklyEnergy.isEmpty {
                    Text("Weekly Solar Energy (kWh)")
                        .font(.headline)
                    Chart {
                        ForEach(Array(viewModel.weeklyEnergy.enumerated()), id: \.0) { index, value in
                            BarMark(
                                x: .value("Day", "Day \(index+1)"),
                                y: .value("Energy", value)
                            )
                        }
                    }
                    .frame(height: 250)
                    .padding()
                }

                Spacer()
            }
            .padding()
        }
    }

    private func updatePanelSettings() {
        viewModel.panelArea = Double(panelAreaInput) ?? 1.5
        viewModel.efficiency = (Double(efficiencyInput) ?? 18) / 100
    }
}

// Custom Button Style
struct FilledButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
    }
}


#Preview {
    ContentView()
}
