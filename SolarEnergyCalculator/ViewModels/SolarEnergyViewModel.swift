//
//  SolarEnergyViewModel.swift
//  SolarEnergyCalculator
//
//  Created by Rahul Ravi Prakash on 12/11/25.
//

import Foundation
import Combine

class SolarEnergyViewModel: ObservableObject {
    @Published var dailyEnergy: Double?
    @Published var weeklyEnergy: [Double] = []
    @Published var isLoading = false

    private let solarService = SolarAPIService()

    var panelArea: Double = 1.5  // m²
    var efficiency: Double = 0.18 // 18%

    func calculateDailyEnergy(latitude: Double, longitude: Double) {
        isLoading = true
        solarService.fetchSolarData(latitude: latitude, longitude: longitude) { [weak self] irradiance, _  in
            DispatchQueue.main.async {
                guard let self = self, let irradiance = irradiance else {
                    self?.isLoading = false
                    return
                }
                self.dailyEnergy = irradiance * self.panelArea * self.efficiency
                self.isLoading = false
            }
        }
    }

    func calculateWeeklyEnergy(latitude: Double, longitude: Double) {
        isLoading = true
        let calendar = Calendar.current
        let today = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"

        var weekEnergy: [Double] = []
        let group = DispatchGroup()

        for i in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            let dateString = formatter.string(from: date)
            group.enter()
            solarService.fetchSolarData(latitude: latitude, longitude: longitude, date: dateString) { irradiance,_  in
                if let irradiance = irradiance {
                    weekEnergy.insert(irradiance * self.panelArea * self.efficiency, at: 0)
                } else {
                    weekEnergy.insert(0, at: 0)
                }
                group.leave()
            }
        }

        group.notify(queue: .main) {
            self.weeklyEnergy = weekEnergy
            self.isLoading = false
        }
    }
}
