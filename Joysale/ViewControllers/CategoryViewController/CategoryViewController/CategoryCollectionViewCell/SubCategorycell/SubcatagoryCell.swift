//
//  SubcatagoryCell.swift
//  Joysale
//
//  Created by HTS-Suriya on 05/12/25.
//

import UIKit

class SubcatagoryCell: UICollectionViewCell {
    
    @IBOutlet weak var catImage: UIImageView!
    @IBOutlet weak var catname: UILabel!
        
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    func configUI() {
        self.catname.config(color: UIColor(named: "appblackcolor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, text: "")
        self.catImage.layer.cornerRadius = 0
    }
    func loadData(_ categoryData: CategoryModel, viewType: Bool) {
        self.catImage.sd_setImage(with: URL(string: categoryData.categoryImg), placeholderImage: #imageLiteral(resourceName: "applogo") , completed: nil)
        self.catname.text = (categoryData.categoryName ?? "")

        self.layoutIfNeeded()
    }
    override func layoutIfNeeded() {
        self.catImage.contentMode = .scaleToFill
    }
}
