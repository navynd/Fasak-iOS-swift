//
//  HomeCategoryCell.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 08/12/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

import UIKit
import SDWebImage

class HomeCategoryCell: UICollectionViewCell {

    let categoryImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    let categoryNameLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 2
        label.lineBreakMode = .byWordWrapping
        label.textAlignment = .center
        label.font = UIFont(name: APP_FONT_REGULAR, size: 13)
        label.textColor = UIColor(named: "appblackcolor")
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        contentView.addSubview(categoryImageView)
        contentView.addSubview(categoryNameLabel)
        
        NSLayoutConstraint.activate([
            // Image view constraints
            categoryImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            categoryImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 5),
            categoryImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -5),
            categoryImageView.heightAnchor.constraint(equalToConstant: 50),
            
            // Label constraints
            categoryNameLabel.topAnchor.constraint(equalTo: categoryImageView.bottomAnchor, constant: 5),
            categoryNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 2),
            categoryNameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -2),
            categoryNameLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -5)
        ])
    }
    
    func loadData(_ categoryData: CategoryModel) {
        self.categoryImageView.sd_setImage(with: URL(string: categoryData.categoryImg), placeholderImage: #imageLiteral(resourceName: "applogo"), completed: nil)
        self.categoryNameLabel.text = categoryData.categoryName ?? ""
    }
}
