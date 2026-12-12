//
//  MovieListInteractor.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

protocol MovieListInteractorProtocol {
    func fetchMovies(genreID: Int, page: Int) async throws -> MovieResponse
}

final class MovieListInteractor: MovieListInteractorProtocol {

    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func fetchMovies(genreID: Int, page: Int) async throws -> MovieResponse {

        let endpoint = APIEndpoint(
            path: "/discover/movie",
            queryItems: [
                URLQueryItem(
                    name: "with_genres",
                    value: String(genreID)
                ),
                URLQueryItem(
                    name: "page",
                    value: String(page)
                ),
                URLQueryItem(
                    name: "language",
                    value: "en-US"
                ),
                URLQueryItem(
                    name: "sort_by",
                    value: "popularity.desc"
                )
            ]
        )

        return try await apiClient.request(endpoint, responseType: MovieResponse.self)
    }
}
