//
//  MovieVideo.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

struct MovieVideo: Decodable, Identifiable {

    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let official: Bool

    var youtubeURL: URL? {
        guard site.lowercased() == "youtube" else {
            return nil
        }

        return URL(string: "https://www.youtube.com/watch?v=\(key)")
    }
}
