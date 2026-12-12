//
//  MovieVideoResponse.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

struct MovieVideoResponse: Decodable {
    let id: Int
    let results: [MovieVideo]
}
