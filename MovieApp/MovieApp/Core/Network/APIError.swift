//
//  APIError.swift
//  MovieApp
//
//  Created by Septian Herryarto on 10/12/26.
//


import Foundation

enum APIError: Error, LocalizedError {

    case invalidURL
    case invalidResponse
    case unauthorized
    case forbidden
    case notFound
    case serverError(statusCode: Int)
    case decodingError(Error)
    case networkError(Error)
    case unknown

    var errorDescription: String? {
        switch self {

        case .invalidURL:
            return "Invalid API URL."

        case .invalidResponse:
            return "Invalid server response."

        case .unauthorized:
            return "TMDB authentication failed. Check your access token."

        case .forbidden:
            return "Access to this resource is forbidden."

        case .notFound:
            return "Requested resource was not found."

        case .serverError(let statusCode):
            return "TMDB server error. Status code: \(statusCode)."

        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"

        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"

        case .unknown:
            return "An unexpected error occurred."
        }
    }
}
