//
//  SolarAPIService.swift
//  SolarEnergyCalculator
//
//  Created by Rahul Ravi Prakash on 12/11/25.
//


import Foundation

class SolarAPIService {
    
    func fetchSolarData(latitude: Double,
                        longitude: Double,
                        date: String? = nil,
                        maxLookbackDays: Int = 7,
                        completion: @escaping (Double?, String?) -> Void) {
        
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let baseDate = date.flatMap { formatter.date(from: $0) } ?? Date()
        
        // Recursive NASA lookup
        func requestNASA(for dayOffset: Int) {
            guard dayOffset <= maxLookbackDays else {
                print("⚠️ No valid NASA data found within \(maxLookbackDays) days — falling back to Open-Meteo.")
                self.fetchOpenMeteoData(latitude: latitude, longitude: longitude, completion: completion)
                return
            }
            
            let queryDate = formatter.string(from: calendar.date(byAdding: .day, value: -dayOffset, to: baseDate)!)
            let urlString = """
            https://power.larc.nasa.gov/api/temporal/daily/point?parameters=ALLSKY_SFC_SW_DWN&community=RE&longitude=\(longitude)&latitude=\(latitude)&start=\(queryDate)&end=\(queryDate)&format=JSON
            """
            
            guard let url = URL(string: urlString) else {
                completion(nil, nil)
                return
            }
            
            URLSession.shared.dataTask(with: url) { data, _, error in
                if let error = error {
                    print("❌ NASA network error:", error)
                    self.fetchOpenMeteoData(latitude: latitude, longitude: longitude, completion: completion)
                    return
                }
                guard let data = data else {
                    self.fetchOpenMeteoData(latitude: latitude, longitude: longitude, completion: completion)
                    return
                }
                
                do {
                    let response = try JSONDecoder().decode(SolarDataResponse.self, from: data)
                    if let irradiance = response.properties.parameter.ALLSKY_SFC_SW_DWN.values.first,
                       irradiance != -999.0 {
                        print("✅ Found valid NASA data for \(queryDate): \(irradiance) kWh/m²/day")
                        completion(irradiance, queryDate)
                    } else {
                        print("⚠️ No valid data for \(queryDate), retrying previous day…")
                        requestNASA(for: dayOffset + 1)
                    }
                } catch {
                    print("❌ NASA parse error:", error)
                    self.fetchOpenMeteoData(latitude: latitude, longitude: longitude, completion: completion)
                }
            }.resume()
        }
        
        // Start with NASA
        requestNASA(for: 0)
    }
    
    // MARK: - Open-Meteo fallback
    private func fetchOpenMeteoData(latitude: Double,
                                    longitude: Double,
                                    completion: @escaping (Double?, String?) -> Void) {
        
        let today = ISO8601DateFormatter().string(from: Date()).prefix(10)
        let urlString = """
        https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&daily=shortwave_radiation_sum&timezone=auto
        """
        
        guard let url = URL(string: urlString) else {
            completion(nil, nil)
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                print("❌ Open-Meteo network error:", error)
                completion(nil, nil)
                return
            }
            guard let data = data else {
                print("❌ No Open-Meteo data received.")
                completion(nil, nil)
                return
            }
            
            do {
                let response = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
                if let radiationWh = response.daily.shortwave_radiation_sum.last {
                    // Convert Wh/m² → kWh/m²
                    let irradianceKWh = radiationWh / 1000.0
                    print("🌤️ Open-Meteo irradiance: \(irradianceKWh) kWh/m²/day")
                    completion(irradianceKWh, String(today))
                } else {
                    print("⚠️ Open-Meteo returned no daily data.")
                    completion(nil, nil)
                }
            } catch {
                print("❌ Open-Meteo parsing error:", error)
                completion(nil, nil)
            }
        }.resume()
    }
}
