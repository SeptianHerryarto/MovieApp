//
//  GenreRouter.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import UIKit

@MainActor
protocol GenreRouterProtocol: AnyObject {
    func showMovies(for genre: Genre)
}

@MainActor
final class GenreRouter: GenreRouterProtocol {

    weak var viewController: UIViewController?

    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    // MARK: - Module Builder

    static func createModule(apiClient: APIClient) -> UIViewController {
        let router = GenreRouter(apiClient: apiClient)
        let interactor = GenreInteractor(apiClient: apiClient)
        let view = GenreViewController()
        let presenter = GenrePresenter(view: view, interactor: interactor, router: router)

        view.presenter = presenter
        router.viewController = view

        return view
    }

    // MARK: - Navigation

    func showMovies(for genre: Genre) {
        let movieListViewController = MovieListRouter.createModule(apiClient: apiClient, genre: genre)
        movieListViewController.title = genre.name

        viewController?.navigationController?.pushViewController(movieListViewController, animated: true)
    }
}
