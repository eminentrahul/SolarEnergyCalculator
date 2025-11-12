//
//  SolarData.Swift
//  SolarEnergyCalculator
//
//  Created by Rahul Ravi Prakash on 12/11/25.
//
//  Defines the data structure for NASA POWER API response

import Foundation

// MARK: - Root response structure
struct SolarDataResponse: Codable {
    let properties: SolarProperties
}

// MARK: - Properties container
struct SolarProperties: Codable {
    let parameter: SolarParameter
}

// MARK: - Parameter containing solar irradiance values
struct SolarParameter: Codable {
    let ALLSKY_SFC_SW_DWN: [String: Double] // key = date, value = kWh/m²/day
}

// MARK: - Open-Meteo Models
struct OpenMeteoResponse: Codable {
    let daily: OpenMeteoDaily
}

struct OpenMeteoDaily: Codable {
    let shortwave_radiation_sum: [Double]
}
