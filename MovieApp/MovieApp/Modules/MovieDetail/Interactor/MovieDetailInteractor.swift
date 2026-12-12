//
//  MovieDetailInteractor.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

protocol MovieDetailInteractorProtocol {

    func fetchMovieDetail(movieID: Int) async throws -> MovieDetail
    func fetchReviews(movieID: Int, page: Int) async throws -> MovieReviewResponse
    func fetchVideos(movieID: Int) async throws -> MovieVideoResponse
}

final class MovieDetailInteractor: MovieDetailInteractorProtocol {

    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    // MARK: - Movie Detail

    func fetchMovieDetail(movieID: Int) async throws -> MovieDetail {

        let endpoint = APIEndpoint(
            path: "/movie/\(movieID)",
            queryItems: [
                URLQueryItem(
                    name: "language",
                    value: "en-US"
                )
            ]
        )

        return try await apiClient.request(endpoint, responseType: MovieDetail.self)
    }

    // MARK: - Movie Reviews

    func fetchReviews(movieID: Int, page: Int) async throws -> MovieReviewResponse {

        let endpoint = APIEndpoint(
            path: "/movie/\(movieID)/reviews",
            queryItems: [
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "language", value: "en-US")
            ]
        )

        return try await apiClient.request(endpoint, responseType: MovieReviewResponse.self)
    }

    // MARK: - Movie Videos

    func fetchVideos(movieID: Int) async throws -> MovieVideoResponse {

        let endpoint = APIEndpoint(
            path: "/movie/\(movieID)/videos",
            queryItems: [
                URLQueryItem(
                    name: "language",
                    value: "en-US"
                )
            ]
        )

        return try await apiClient.request(endpoint, responseType: MovieVideoResponse.self)
    }
}
