//
//  MovieDetailViewController.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import UIKit

@MainActor
final class MovieDetailViewController: UIViewController {

    // MARK: - Properties

    var presenter: MovieDetailPresenter!
    private var trailerURL: URL?

    private var backdropTask: Task<Void, Never>?
    private var posterTask: Task<Void, Never>?

    private let reviewLoadingIndicator = UIActivityIndicatorView(style: .medium)

    // MARK: - Scroll View

    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.delegate = self
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()

    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 16
        return stack
    }()

    // MARK: - Movie Images

    private let backdropImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .secondarySystemBackground

        imageView.isAccessibilityElement = true
        imageView.accessibilityIdentifier = "movieDetail.backdrop"

        return imageView
    }()

    private let posterImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 10
        imageView.backgroundColor = .secondarySystemBackground
        
        imageView.isAccessibilityElement = true
        imageView.accessibilityIdentifier = "movieDetail.poster"
        return imageView
    }()

    // MARK: - Labels

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.accessibilityIdentifier = "movieDetail.title"
        label.numberOfLines = 0
        return label
    }()

    private let metadataLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13)
        label.textColor = .secondaryLabel
        label.accessibilityIdentifier = "movieDetail.metadata"
        label.numberOfLines = 0
        return label
    }()

    private let ratingLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .systemOrange
        label.accessibilityIdentifier = "movieDetail.rating"
        return label
    }()

    private let overviewLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15)
        label.numberOfLines = 0
        label.textColor = .secondaryLabel
        label.accessibilityIdentifier = "movieDetail.overview"
        return label
    }()

    // MARK: - Sections

    private let reviewsStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        return stack
    }()

    private let trailerButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Watch Trailer"
        configuration.image = UIImage(systemName: "play.fill")
        configuration.imagePadding = 8
        configuration.cornerStyle = .medium

        let button = UIButton(configuration: configuration)
        button.accessibilityIdentifier = "movieDetail.watchTrailer"
        button.accessibilityValue = "loading"
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isEnabled = false

        return button
    }()

    private let detailLoadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private let trailerContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // MARK: - Initialization

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground

        setupUI()
        setupActions()

        presenter.viewDidLoad()
    }

    deinit {
        backdropTask?.cancel()
        posterTask?.cancel()
    }

    // MARK: - Setup UI

    private func setupUI() {

        view.addSubview(scrollView)
        view.addSubview(detailLoadingIndicator)

        scrollView.addSubview(contentStack)

        contentStack.addArrangedSubview(backdropImageView)
        contentStack.addArrangedSubview(createMovieInformationView())
        contentStack.addArrangedSubview(createOverviewSection())
        contentStack.addArrangedSubview(trailerContainer)
        contentStack.addArrangedSubview(createReviewsSection())
        
        trailerContainer.addSubview(trailerButton)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            backdropImageView.heightAnchor.constraint(equalToConstant: 200),

            detailLoadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            detailLoadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            trailerButton.topAnchor.constraint(equalTo: trailerContainer.topAnchor, constant: 8),
            trailerButton.bottomAnchor.constraint(equalTo: trailerContainer.bottomAnchor, constant: -8),
            trailerButton.leadingAnchor.constraint(equalTo: trailerContainer.leadingAnchor, constant: 16),
            trailerButton.trailingAnchor.constraint(equalTo: trailerContainer.trailingAnchor, constant: -16)
        ])
    }

    private func createMovieInformationView() -> UIView {
        let container = UIView()

        let informationStack = UIStackView()
        informationStack.translatesAutoresizingMaskIntoConstraints = false
        informationStack.axis = .vertical
        informationStack.spacing = 8

        container.addSubview(posterImageView)
        container.addSubview(informationStack)

        informationStack.addArrangedSubview(titleLabel)
        informationStack.addArrangedSubview(metadataLabel)
        informationStack.addArrangedSubview(ratingLabel)

        NSLayoutConstraint.activate([
            posterImageView.topAnchor.constraint(equalTo: container.topAnchor),
            posterImageView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            posterImageView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            posterImageView.widthAnchor.constraint(equalToConstant: 105),
            posterImageView.heightAnchor.constraint(equalToConstant: 155),

            informationStack.leadingAnchor.constraint(equalTo: posterImageView.trailingAnchor, constant: 12),
            informationStack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            informationStack.centerYAnchor.constraint(equalTo: posterImageView.centerYAnchor)
        ])

        return container
    }

    private func createOverviewSection() -> UIView {
        let container = createSectionContainer(title: "Overview")

        let label = container.arrangedSubviews.last
        _ = label
        container.addArrangedSubview(overviewLabel)

        return container
    }

    private func createReviewsSection() -> UIView {
        let container = createSectionContainer(title: "User Reviews")

        container.addArrangedSubview(reviewsStack)
        reviewLoadingIndicator.hidesWhenStopped = true
        container.addArrangedSubview(reviewLoadingIndicator)

        return container
    }

    private func createSectionContainer(title: String) -> UIStackView {

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.isLayoutMarginsRelativeArrangement = true
        stack.layoutMargins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)

        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 19, weight: .bold)
        
        if title == "User Reviews" {
            label.accessibilityIdentifier = "movieDetail.reviews.title"
        }

        stack.addArrangedSubview(label)
        return stack
    }

    private func setupActions() {
        trailerButton.addTarget(self, action: #selector(watchTrailerTapped), for: .touchUpInside)
    }

    // MARK: - Image Loading

    private func loadImage(from url: URL?, into imageView: UIImageView, task: inout Task<Void, Never>?) {

        task?.cancel()

        ImagePlaceholder.set(on: imageView, size: 48)
        imageView.accessibilityValue = "loading"

        guard let url else {
            imageView.accessibilityValue = "unavailable"
            return
        }

        task = Task { [weak imageView] in

            do {
                let (data, response) = try await URLSession.shared.data(
                    from: url
                )

                guard !Task.isCancelled, let response = response as? HTTPURLResponse, (200...299).contains(response.statusCode), let image = UIImage(data: data), let imageView
                else {
                    return
                }

                imageView.image = image
                imageView.accessibilityValue = "loaded"

            } catch {
                guard !Task.isCancelled, let imageView else {
                    return
                }
                
                imageView.accessibilityValue = "failed"
            }
        }
    }

    // MARK: - Trailer

    @objc private func watchTrailerTapped() {

        guard let trailerURL else {
            return
        }

        UIApplication.shared.open(trailerURL)
    }

    // MARK: - Review Rendering

    
    private func createReviewCard(review: MovieReview) -> UIView {

        // MARK: - Card Container

        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = .secondarySystemBackground
        card.layer.cornerRadius = 12
        card.layer.borderWidth = 0.5
        card.layer.borderColor = UIColor.separator.cgColor
        card.clipsToBounds = true

        card.accessibilityIdentifier = "movieDetail.review.\(review.id)"

        // MARK: - Author

        let authorLabel = UILabel()
        authorLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        authorLabel.textColor = .label
        authorLabel.text = review.displayName
        authorLabel.numberOfLines = 1
        authorLabel.lineBreakMode = .byTruncatingTail

        authorLabel.accessibilityIdentifier = "movieDetail.review.author.\(review.id)"

        // MARK: - Rating

        let ratingLabel = UILabel()
        ratingLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        ratingLabel.textColor = .systemOrange
        ratingLabel.textAlignment = .right

        if let rating = review.authorDetails.rating {
            ratingLabel.text = String(format: "★ %.1f / 10", rating)
        } else {
            ratingLabel.text = "No rating"
        }

        ratingLabel.setContentHuggingPriority(.required, for: .horizontal)

        // MARK: - Header

        let headerStack = UIStackView(arrangedSubviews: [authorLabel, ratingLabel])

        headerStack.axis = .horizontal
        headerStack.alignment = .center
        headerStack.distribution = .fill
        headerStack.spacing = 12

        // MARK: - Review Content

        let contentLabel = UILabel()
        contentLabel.font = .systemFont(ofSize: 14)
        contentLabel.textColor = .secondaryLabel
        contentLabel.numberOfLines = 5
        contentLabel.lineBreakMode = .byTruncatingTail
        contentLabel.text = review.content

        contentLabel.accessibilityIdentifier = "movieDetail.review.content.\(review.id)"

        // MARK: - Main Stack

        let stack = UIStackView(arrangedSubviews: [headerStack, contentLabel])

        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 10

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
        ])

        return card
    }

    
    // MARK: - Empty Reviews

    private func createEmptyReviewsView() -> UIView {

        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = .secondarySystemBackground
        container.layer.cornerRadius = 12
        container.clipsToBounds = true
        container.accessibilityIdentifier = "movieDetail.reviews.empty"

        let iconView = UIImageView(image: UIImage(systemName: "text.bubble"))
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.tintColor = .secondaryLabel
        iconView.contentMode = .scaleAspectFit

        let titleLabel = UILabel()
        titleLabel.text = "No Reviews Yet"
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.textAlignment = .center

        let descriptionLabel = UILabel()
        descriptionLabel.text = "Be the first to share your thoughts about this movie."
        descriptionLabel.font = .systemFont(ofSize: 13)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.textAlignment = .center
        descriptionLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [iconView, titleLabel, descriptionLabel])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 10

        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor,constant: -20),

            iconView.widthAnchor.constraint(equalToConstant: 28),
            iconView.heightAnchor.constraint(equalToConstant: 28)
        ])

        return container
    }

    private func presentError(title: String, message: String) {

        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
}

// MARK: - MovieDetailViewProtocol

extension MovieDetailViewController: MovieDetailViewProtocol {

    // MARK: Movie Detail

    func showDetailLoading() {
        detailLoadingIndicator.startAnimating()
    }

    func hideDetailLoading() {
        detailLoadingIndicator.stopAnimating()
    }

    func showMovieDetail(_ detail: MovieDetail) {

        titleLabel.text = detail.title
        overviewLabel.text = detail.overview

        let releaseDate = detail.releaseDate ?? "Unknown"
        let runtime = detail.runtime.map {"\($0) min"} ?? "Unknown duration"

        metadataLabel.text = """
        \(releaseDate) · \(runtime)
        """

        ratingLabel.text = String(format: "★ %.1f / 10 · %d votes", detail.voteAverage, detail.voteCount)
        
        loadImage(from: detail.backdropURL, into: backdropImageView, task: &backdropTask)
        loadImage(from: detail.posterURL, into: posterImageView, task: &posterTask)
    }

    func showDetailError(_ message: String) {
        presentError(title: "Unable to Load Movie", message: message)
    }

    // MARK: Reviews

    func showReviewsLoading() {
        reviewLoadingIndicator.startAnimating()
    }

    func hideReviewsLoading() {
        reviewLoadingIndicator.stopAnimating()
    }

    func showReviews(_ reviews: [MovieReview]) {

        reviewsStack.arrangedSubviews.forEach {
            reviewsStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        guard !reviews.isEmpty else {
            reviewsStack.addArrangedSubview(createEmptyReviewsView())
            return
        }

        reviews.forEach { review in
            reviewsStack.addArrangedSubview(
                createReviewCard(review: review)
            )
        }
    }

    func appendReviews(_ reviews: [MovieReview]) {

        reviews.forEach { review in
            reviewsStack.addArrangedSubview(
                createReviewCard(review: review)
            )
        }
    }

    func showReviewsError(_ message: String) {
        presentError(title: "Unable to Load Reviews", message: message)
    }

    // MARK: Videos

    func showTrailer(_ url: URL?) {

        trailerURL = url
        trailerButton.isEnabled = url != nil

        trailerButton.configuration?.title = url == nil ? "Trailer Unavailable" : "Watch Trailer"
        trailerButton.accessibilityValue = url == nil ? "unavailable" : "available"
    }

    func showVideosError(_ message: String) {

        trailerURL = nil
        trailerButton.isEnabled = false
        trailerButton.configuration?.title = "Trailer Unavailable"
        trailerButton.accessibilityValue = "unavailable"
        
        print("Video loading error: \(message)")
    }
}

// MARK: - Scroll View Pagination

extension MovieDetailViewController: UIScrollViewDelegate {

    func scrollViewDidScroll(_ scrollView: UIScrollView) {

        let visibleHeight = scrollView.frame.height
        let contentHeight = scrollView.contentSize.height
        let offsetY = scrollView.contentOffset.y

        guard contentHeight > visibleHeight else {
            return
        }

        let distanceFromBottom = contentHeight - visibleHeight - offsetY

        if distanceFromBottom < 300 {
            presenter.loadNextReviews()
        }
    }
}
