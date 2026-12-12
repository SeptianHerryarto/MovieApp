//
//  APIClient.swift
//  MovieApp
//
//  Created by Septian Herryarto on 10/12/26.
//

import Foundation

final class APIClient {

    private let session: URLSession
    private let accessToken: String
    private let decoder: JSONDecoder

    init(accessToken: String, session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.accessToken = accessToken
        self.session = session
        self.decoder = decoder
    }

    func request<T: Decodable>(_ endpoint: APIEndpoint, responseType: T.Type) async throws -> T {
        guard !accessToken.isEmpty else {
            throw APIError.unauthorized
        }

        var request = try endpoint.makeURLRequest()

        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            switch httpResponse.statusCode {
            case 200...299:
                break

            case 401:
                throw APIError.unauthorized

            case 403:
                throw APIError.forbidden

            case 404:
                throw APIError.notFound

            case 500...599:
                throw APIError.serverError(statusCode: httpResponse.statusCode)

            default:
                throw APIError.serverError(statusCode: httpResponse.statusCode)
            }

            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw APIError.decodingError(error)
            }

        } catch let error as APIError {
            throw error

        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()

        } catch {
            throw APIError.networkError(error)
        }
    }
}
