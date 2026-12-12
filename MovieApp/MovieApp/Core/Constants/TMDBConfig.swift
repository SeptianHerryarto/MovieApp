//
//  TMDBConfig.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

enum TMDBConfig {
    static var accessToken: String {
        ProcessInfo.processInfo.environment["TMDB_ACCESS_TOKEN"] ?? ""
    }
}
