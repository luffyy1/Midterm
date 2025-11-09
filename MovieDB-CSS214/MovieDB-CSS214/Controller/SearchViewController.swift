//
//  SearchViewController.swift
//  MovieDB-CSS214
//
//  Created by Mac on 09.11.2025.
//

import UIKit
import SnapKit

class SearchViewController: UIViewController {
    
    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.register(MovieSearchCell.self, forCellWithReuseIdentifier: MovieSearchCell.identifier)
        collectionView.keyboardDismissMode = .onDrag
        return collectionView
    }()
    
    private let searchController = UISearchController(searchResultsController: nil)
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "Search for movies"
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = .systemGray
        label.isHidden = false
        return label
    }()
    
    private var movies: [Result] = []
    private var currentTask: URLSessionDataTask?
    private var searchTimer: Timer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupSearchController()
    }
    
    private func setupUI() {
        title = "Search"
        view.backgroundColor = .systemBackground
        
        view.addSubview(collectionView)
        view.addSubview(emptyStateLabel)
        
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        emptyStateLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        collectionView.delegate = self
        collectionView.dataSource = self
    }
    
    private func setupSearchController() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search movies..."
        searchController.searchBar.searchBarStyle = .minimal
        navigationItem.searchController = searchController
        definesPresentationContext = true
    }
    
    private func updateEmptyState() {
        let isEmpty = movies.isEmpty
        let isSearching = searchController.searchBar.text?.isEmpty == false
        
        if isEmpty && isSearching {
            emptyStateLabel.text = "No movies found"
            emptyStateLabel.isHidden = false
        } else if isEmpty {
            emptyStateLabel.text = "Search for movies"
            emptyStateLabel.isHidden = false
        } else {
            emptyStateLabel.isHidden = true
        }
    }
}

extension SearchViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        updateEmptyState()
        return movies.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MovieSearchCell.identifier,
            for: indexPath
        ) as? MovieSearchCell else {
            return UICollectionViewCell()
        }
        
        let movie = movies[indexPath.item]
        cell.configure(with: movie)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat = 16
        let collectionViewSize = collectionView.frame.size.width - padding * 3
        let width = collectionViewSize / 2
        return CGSize(width: width, height: width * 1.6)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let movie = movies[indexPath.item]
        guard let movieID = movie.id else { return }
        
        let movieDetailVC = MovieDetailViewController()
        movieDetailVC.movieID = movieID
        
        NetworkManager.shared.loadVideo(movieID: movieID) { result in
            let trailer = result.first(where: { $0.type == "Trailer" }) ?? result.first
            movieDetailVC.trailerKey = trailer?.key
        }
        
        navigationController?.pushViewController(movieDetailVC, animated: true)
    }
}

extension SearchViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        guard let query = searchController.searchBar.text, !query.isEmpty else {
            movies.removeAll()
            collectionView.reloadData()
            updateEmptyState()
            return
        }
        
        searchTimer?.invalidate()
        
        searchTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { [weak self] _ in
            self?.performSearch(with: query)
        }
    }
    
    private func performSearch(with query: String) {
        currentTask?.cancel()
        
        currentTask = NetworkManager.shared.searchMovies(query: query) { [weak self] result in
            DispatchQueue.main.async {
                self?.movies = result
                self?.collectionView.reloadData()
                self?.updateEmptyState()
            }
        }
    }
}
