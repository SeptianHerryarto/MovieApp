//
//  MovieDetailRouter.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import UIKit

@MainActor
final class MovieDetailRouter {

    // MARK: - Module Builder

    static func createModule(apiClient: APIClient, movie: Movie) -> UIViewController {

        let interactor = MovieDetailInteractor(apiClient: apiClient)
        let view = MovieDetailViewController()
        let presenter = MovieDetailPresenter(
            view: view,
            interactor: interactor,
            movie: movie
        )

        view.presenter = presenter
        return view
    }
}
