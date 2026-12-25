//
//  HomeHeaderCollectionViewCell.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 12/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import NVActivityIndicatorView

class HomeHeaderCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var activityView: NVActivityIndicatorView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var pageControll: UIPageControl!
    var bannerData = [BannerDatumModel]()
    var categoryData = [CategoryModel]()
    
    var viewType = 0
    var timer: Timer?
    var itemCount = 0
    var homeVC: HomeViewController?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        self.collectionView.register(UINib(nibName: "BannerCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "BannerCollectionViewCell")

    }
    func loadData(_ bannerData: [BannerDatumModel]) {
        self.bannerData = bannerData
        self.pageControll.numberOfPages = bannerData.count
        self.pageControll.isHidden = bannerData.count <= 1
        if bannerData.isEmpty {
            self.pageControll.currentPage = 0
        } else if self.pageControll.currentPage >= bannerData.count {
            self.pageControll.currentPage = 0
        }
        self.collectionView.reloadData()
        if !bannerData.isEmpty && self.pageControll.currentPage == 0 {
            self.collectionView.setContentOffset(.zero, animated: false)
        }
    }
}
extension HomeHeaderCollectionViewCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return bannerData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "BannerCollectionViewCell", for: indexPath) as! BannerCollectionViewCell
        if indexPath.row < self.bannerData.count {
            let imageUrlStr = (bannerData[indexPath.row].bannerImage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if let imageUrl = URL(string: imageUrlStr), !imageUrlStr.isEmpty {
                self.activityView.startAnimating()
                self.activityView.isHidden = false
                cell.bannerImageView.sd_setImage(with: imageUrl) { (image, error, cache, url) in
                    self.activityView.stopAnimating()
                    self.activityView.isHidden = true
                    if error != nil {
                        cell.bannerImageView.image = #imageLiteral(resourceName: "applogo")
                    }
                }
            } else {
                self.activityView.stopAnimating()
                self.activityView.isHidden = true
                cell.bannerImageView.image = #imageLiteral(resourceName: "applogo")
            }
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard indexPath.row < bannerData.count else { return }
        let urlStr = (bannerData[indexPath.row].bannerURL ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !urlStr.isEmpty else { return }
        self.homeVC?.bannerURLAct(urlStr)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: self.frame.width, height: 250)
    }
     func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        for cell in collectionView.visibleCells {
             if let index = collectionView.indexPath(for: cell) {
                self.pageControll.currentPage = index.row
            }
        }
    }
}
