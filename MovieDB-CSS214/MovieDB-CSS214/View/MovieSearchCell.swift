//
//  MovieSearchCell.swift
//  MovieDB-CSS214
//
//  Created by Mac on 09.11.2025.
//

import UIKit
import SnapKit

class MovieSearchCell: UICollectionViewCell {
    static let identifier = "MovieSearchCell"
    
    private let posterImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = .systemGray6
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .label
        label.numberOfLines = 2
        return label
    }()
    
    private let ratingView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4
        return view
    }()
    
    private let ratingLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        label.textAlignment = .center
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(posterImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(ratingView)
        ratingView.addSubview(ratingLabel)
        
        posterImageView.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(posterImageView.snp.width).multipliedBy(1.5)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(posterImageView.snp.bottom).offset(8)
            make.left.right.equalToSuperview()
        }
        
        ratingView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.right.equalToSuperview().offset(-8)
            make.width.height.equalTo(30)
        }
        
        ratingLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    func configure(with movie: Result) {
        titleLabel.text = movie.title
        
        if let voteAverage = movie.voteAverage {
            ratingLabel.text = String(format: "%.1f", voteAverage)
            setupRatingColor(voteAverage: voteAverage)
        } else {
            ratingLabel.text = "N/A"
            ratingView.backgroundColor = .gray
            ratingLabel.textColor = .white
        }
        
        if let posterPath = movie.posterPath {
            NetworkManager.shared.loadImage(posterPath: posterPath) { [weak self] data in
                self?.posterImageView.image = UIImage(data: data)
            }
        } else {
            posterImageView.image = UIImage(systemName: "film")
            posterImageView.tintColor = .systemGray
        }
    }
    
    private func setupRatingColor(voteAverage: Double) {
        switch voteAverage {
        case 0..<5:
            ratingView.backgroundColor = .systemRed
            ratingLabel.textColor = .white
        case 5..<7:
            ratingView.backgroundColor = .systemGray
            ratingLabel.textColor = .white
        case 7..<8:
            ratingView.backgroundColor = .systemGreen
            ratingLabel.textColor = .white
        case 8...10:
            ratingView.backgroundColor = .systemYellow
            ratingLabel.textColor = .black
        default:
            ratingView.backgroundColor = .systemGray
            ratingLabel.textColor = .white
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        posterImageView.image = nil
        titleLabel.text = nil
        ratingLabel.text = nil
    }
}
