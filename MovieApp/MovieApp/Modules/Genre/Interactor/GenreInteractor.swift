//
//  GenreInteractor.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

protocol GenreInteractorProtocol {
    func fetchGenres() async throws -> [Genre]
}

final class GenreInteractor: GenreInteractorProtocol {

    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func fetchGenres() async throws -> [Genre] {
        let endpoint = APIEndpoint(
            path: "/genre/movie/list",
            queryItems: [
                URLQueryItem(name: "language", value: "en-US")
            ]
        )

        let response = try await apiClient.request(endpoint, responseType: GenreResponse.self)
        return response.genres
    }
}
