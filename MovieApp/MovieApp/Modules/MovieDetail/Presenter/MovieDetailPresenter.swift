//
//  MovieDetailPresenter.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

// MARK: - View Protocol

@MainActor
protocol MovieDetailViewProtocol: AnyObject {

    func showDetailLoading()
    func hideDetailLoading()
    func showMovieDetail(_ detail: MovieDetail)
    func showDetailError(_ message: String)

    func showReviewsLoading()
    func hideReviewsLoading()
    func showReviews(_ reviews: [MovieReview])
    func appendReviews(_ reviews: [MovieReview])
    func showReviewsError(_ message: String)

    func showTrailer(_ url: URL?)
    func showVideosError(_ message: String)
}

// MARK: - Presenter

@MainActor
final class MovieDetailPresenter {

    // MARK: - Dependencies

    private weak var view: MovieDetailViewProtocol?
    private let interactor: MovieDetailInteractorProtocol
    private let movie: Movie

    // MARK: - Review Pagination

    private var currentReviewPage = 0
    private var totalReviewPages = 1

    private var isLoadingReviews = false
    private var hasLoadedInitialReviews = false

    private var reviews: [MovieReview] = []

    // MARK: - Initialization

    init(view: MovieDetailViewProtocol, interactor: MovieDetailInteractorProtocol, movie: Movie) {
        self.view = view
        self.interactor = interactor
        self.movie = movie
    }

    // MARK: - Lifecycle

    func viewDidLoad() {
        fetchMovieDetail()
        fetchInitialReviews()
        fetchVideos()
    }

    // MARK: - Movie Detail

    private func fetchMovieDetail() {

        view?.showDetailLoading()

        Task { [weak self] in
            guard let self else {
                return
            }

            defer {
                view?.hideDetailLoading()
            }

            do {
                let detail = try await interactor.fetchMovieDetail(movieID: movie.id)

                view?.showMovieDetail(detail)
            } catch {
                view?.showDetailError(error.localizedDescription)
            }
        }
    }

    // MARK: - Reviews

    private func fetchInitialReviews() {
        guard !hasLoadedInitialReviews else {
            return
        }

        hasLoadedInitialReviews = true
        fetchReviews(isInitial: true)
    }

    func loadNextReviews() {

        guard !isLoadingReviews else {
            return
        }
        guard currentReviewPage < totalReviewPages else {
            return
        }

        fetchReviews(isInitial: false)
    }

    private func fetchReviews(isInitial: Bool) {

        guard !isLoadingReviews else {
            return
        }

        isLoadingReviews = true
        view?.showReviewsLoading()

        let nextPage = isInitial ? 1 : currentReviewPage + 1

        Task { [weak self] in
            guard let self else {
                return
            }

            defer {
                isLoadingReviews = false
                view?.hideReviewsLoading()
            }

            do {
                let response = try await interactor.fetchReviews(movieID: movie.id, page: nextPage)

                currentReviewPage = response.page
                totalReviewPages = response.totalPages

                if isInitial {
                    reviews = response.results
                    view?.showReviews(response.results)
                } else {
                    reviews.append(contentsOf: response.results)
                    view?.appendReviews(response.results)
                }

            } catch {
                view?.showReviewsError(error.localizedDescription)
            }
        }
    }

    // MARK: - Videos

    private func fetchVideos() {

        Task { [weak self] in
            guard let self else {
                return
            }

            do {
                let response = try await interactor.fetchVideos(movieID: movie.id)
                let youtubeVideos = response.results.filter {$0.site.lowercased() == "youtube"}
                let trailer = youtubeVideos.first {$0.type.lowercased() == "trailer" && $0.official} ?? youtubeVideos.first {$0.type.lowercased() == "trailer"}

                view?.showTrailer(trailer?.youtubeURL)
            } catch {
                view?.showVideosError(error.localizedDescription)
            }
        }
    }
}
