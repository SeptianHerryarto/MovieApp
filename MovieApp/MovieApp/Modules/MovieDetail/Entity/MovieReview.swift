//
//  MovieReview.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import Foundation

struct MovieReview: Decodable, Identifiable {

    let id: String
    let author: String
    let content: String
    let createdAt: String
    let authorDetails: AuthorDetails

    struct AuthorDetails: Decodable {
        let name: String?
        let username: String
        let rating: Double?
        let avatarPath: String?

        enum CodingKeys: String, CodingKey {
            case name
            case username
            case rating
            case avatarPath = "avatar_path"
        }
    }

    var displayName: String {
        authorDetails.name?.isEmpty == false ? authorDetails.name! : author
    }

    enum CodingKeys: String, CodingKey {
        case id
        case author
        case content
        case createdAt = "created_at"
        case authorDetails = "author_details"
    }
}
