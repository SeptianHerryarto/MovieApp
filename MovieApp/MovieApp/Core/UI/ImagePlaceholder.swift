//
//  ImagePlaceholder.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import UIKit

enum ImagePlaceholder {

    static func set(on imageView: UIImageView, size: CGFloat = 32) {
        let configuration = UIImage.SymbolConfiguration(pointSize: size, weight: .regular)

        imageView.image = UIImage(systemName: "film", withConfiguration: configuration)

        imageView.tintColor = .tertiaryLabel
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .secondarySystemBackground
        imageView.clipsToBounds = true
    }
}
