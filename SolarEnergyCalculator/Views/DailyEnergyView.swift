//
//  DailyEnergyView.swift
//  SolarEnergyCalculator
//
//  Created by Rahul Ravi Prakash on 12/11/25.
//

import SwiftUI

struct DailyEnergyView: View {
    let energy: Double

    var body: some View {
        VStack {
            Text("Estimated Daily Energy")
                .font(.headline)
            Text(String(format: "%.2f kWh", energy))
                .font(.title)
                .bold()
                .foregroundColor(.orange)
        }
        .padding()
        .background(Color.yellow.opacity(0.2))
        .cornerRadius(12)
    }
}
