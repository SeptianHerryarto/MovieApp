//
//  APIEndpoint.swift
//  MovieApp
//
//  Created by Septian Herryarto on 10/12/26.
//

import Foundation

struct APIEndpoint {

    private let baseURL = "https://api.themoviedb.org/3"

    let path: String
    let queryItems: [URLQueryItem]

    init(path: String, queryItems: [URLQueryItem] = []) {
        self.path = path
        self.queryItems = queryItems
    }

    func makeURLRequest() throws -> URLRequest {
        let fullPath = baseURL + path

        guard var components = URLComponents(string: fullPath) else {
            throw APIError.invalidURL
        }

        components.queryItems = queryItems.isEmpty ? nil : queryItems

        guard let url = components.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        return request
    }
}
