//
//  MovieListRouter.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//


import UIKit

@MainActor
protocol MovieListRouterProtocol: AnyObject {
    func showMovieDetail(for movie: Movie)
}

@MainActor
final class MovieListRouter: MovieListRouterProtocol {

    // MARK: - Properties

    weak var viewController: UIViewController?

    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    // MARK: - Module Builder

    static func createModule(apiClient: APIClient,genre: Genre) -> UIViewController {

        let router = MovieListRouter(apiClient: apiClient)
        let interactor = MovieListInteractor(apiClient: apiClient)
        let view = MovieListViewController()
        let presenter = MovieListPresenter(view: view, interactor: interactor, genre: genre, router: router)

        view.presenter = presenter
        router.viewController = view

        return view
    }

    // MARK: - Navigation

    func showMovieDetail(for movie: Movie) {

        let detailViewController = MovieDetailRouter.createModule(apiClient: apiClient, movie: movie)

        detailViewController.title = movie.title
        viewController?.navigationController?.pushViewController(detailViewController, animated: true)
    }
}

