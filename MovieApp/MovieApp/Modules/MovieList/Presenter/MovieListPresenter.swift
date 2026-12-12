//
//  MovieListPresenter.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

@MainActor
protocol MovieListViewProtocol: AnyObject {
    func showLoading()
    func hideLoading()
    func showMovies(_ movies: [Movie])
    func appendMovies(_ movies: [Movie])
    func showError(_ message: String)
}

@MainActor
final class MovieListPresenter {

    private weak var view: MovieListViewProtocol?
    private let interactor: MovieListInteractorProtocol
    private let genre: Genre
    private let router: MovieListRouterProtocol

    private var currentPage = 0
    private var totalPages = 1
    private var isLoading = false
    private var hasLoadedInitialPage = false

    private var movies: [Movie] = []

    init(view: MovieListViewProtocol, interactor: MovieListInteractorProtocol, genre: Genre, router: MovieListRouterProtocol) {
        self.view = view
        self.interactor = interactor
        self.genre = genre
        self.router = router
    }

    // MARK: - View Lifecycle

    func viewDidLoad() {
        guard !hasLoadedInitialPage else {
            return
        }

        hasLoadedInitialPage = true
        fetchMovies(isInitial: true)
    }
    
    // MARK: - Movie Selection

    func didSelectMovie(_ movie: Movie) {
        router.showMovieDetail(for: movie)
    }

    // MARK: - Pagination

    func loadNextPage() {
        guard !isLoading else {
            return
        }
        guard currentPage < totalPages else {
            return
        }
        guard hasLoadedInitialPage else {
            return
        }

        fetchMovies(isInitial: false)
    }

    // MARK: - Fetch Movies

    private func fetchMovies(isInitial: Bool) {

        guard !isLoading else {
            return
        }

        isLoading = true
        view?.showLoading()

        let nextPage = isInitial ? 1 : currentPage + 1

        Task { [weak self] in
            guard let self else {
                return
            }

            defer {
                self.isLoading = false
                self.view?.hideLoading()
            }

            do {
                let response = try await interactor.fetchMovies(genreID: genre.id, page: nextPage)

                currentPage = response.page
                totalPages = response.totalPages

                if isInitial {
                    movies = response.results
                    view?.showMovies(response.results)
                } else {
                    movies.append(contentsOf: response.results)
                    view?.appendMovies(response.results)
                }

            } catch {
                view?.showError(error.localizedDescription)
            }
        }
    }
}
