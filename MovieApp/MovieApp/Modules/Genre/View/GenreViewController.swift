//
//  GenreViewController.swift
//  MovieApp
//
//  Created by Septian Herryarto on 11/12/26.
//

import UIKit

@MainActor
final class GenreViewController: UIViewController {

    // MARK: - Properties

    var presenter: GenrePresenter?
    private var genres: [Genre] = []

    // MARK: - UI Components

    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "GenreCell")
        tableView.separatorStyle = .singleLine
        return tableView
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "No genres available."
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.isHidden = true
        return label
    }()
    
    private lazy var errorView: ErrorStateView = {
        let view = ErrorStateView()
        view.isUserInteractionEnabled = true
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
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

        setupUI()
        setupTableView()

        presenter?.viewDidLoad()
    }

    // MARK: - Setup

    private func setupUI() {
        title = "Movie Genres"
        view.backgroundColor = .systemBackground

        view.addSubview(tableView)
        view.addSubview(activityIndicator)
        view.addSubview(emptyLabel)
        view.addSubview(errorView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            errorView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            errorView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        
        errorView.onRetry = { [weak self] in
            self?.presenter?.retry()
        }
    }

    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
    }
}

// MARK: - GenreViewProtocol

extension GenreViewController: GenreViewProtocol {
    
    func showLoading() {
        activityIndicator.startAnimating()
        tableView.isHidden = true
        emptyLabel.isHidden = true
        errorView.isHidden = true
    }

    func hideLoading() {
        activityIndicator.stopAnimating()
    }

    func showGenres(_ genres: [Genre]) {
        self.genres = genres

        errorView.isHidden = true
        tableView.isHidden = genres.isEmpty
        emptyLabel.isHidden = !genres.isEmpty

        tableView.reloadData()
    }

    func showError(_ message: String) {
        genres = []
        tableView.reloadData()

        tableView.isHidden = true
        emptyLabel.isHidden = true
        errorView.isHidden = false

        errorView.configure(message: message)
    }
}

// MARK: - UITableViewDataSource

extension GenreViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return genres.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "GenreCell",for: indexPath)
        let genre = genres[indexPath.row]

        var content = cell.defaultContentConfiguration()
        content.text = genre.name
        content.secondaryText = "Explore movies"
        content.textProperties.font = .systemFont(ofSize: 16, weight: .medium)

        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator

        return cell
    }
}

// MARK: - UITableViewDelegate

extension GenreViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let selectedGenre = genres[indexPath.row]
        presenter?.didSelectGenre(selectedGenre)
    }
}
