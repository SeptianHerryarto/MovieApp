//
//  GenrePresenter.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

@MainActor
final class GenrePresenter {

    private weak var view: GenreViewProtocol?
    private let interactor: GenreInteractorProtocol
    private let router: GenreRouterProtocol

    init(view: GenreViewProtocol, interactor: GenreInteractorProtocol, router: GenreRouterProtocol) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }

    func viewDidLoad() {
        fetchGenres()
    }
    
    func retry() {
        fetchGenres()
    }

    func didSelectGenre(_ genre: Genre) {
        router.showMovies(for: genre)
    }

    private func fetchGenres() {
        view?.showLoading()

        Task { defer { view?.hideLoading()}
            do {
                let genres = try await interactor.fetchGenres()
                view?.showGenres(genres)

            } catch is CancellationError {
                return
            } catch {
                view?.showError(error.localizedDescription)
            }
        }
    }
}

