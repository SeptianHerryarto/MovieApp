//
//  GenreViewProtocol.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

@MainActor
protocol GenreViewProtocol: AnyObject {
    func showLoading()
    func hideLoading()
    func showGenres(_ genres: [Genre])
    func showError(_ message: String)
}
