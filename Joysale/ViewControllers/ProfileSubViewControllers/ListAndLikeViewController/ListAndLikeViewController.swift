//
//  ListAndLikeViewController.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 11/07/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit

class ListAndLikeViewController: UIViewController {

    @IBOutlet weak var bottomLoader: UIActivityIndicatorView!
    @IBOutlet weak var noItemDesLabel: UILabel!
    @IBOutlet weak var noItemTitleLabel: UILabel!
    @IBOutlet weak var noItemStackView: UIStackView!

    @IBOutlet weak var collectionView: UICollectionView!
    var viewModel = ExchangeViewModel()
    var userId = ""
    let delegate = UIApplication.shared.delegate as! AppDelegate
    private let refreshControl = UIRefreshControl()

    var itemModel = [ItemModel]()
    var likedModel = [ItemModel]()
    var offset = 0
    var isFound = true

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        self.configUI()
        // Do any additional setup after loading the view.
    }
    override func viewDidAppear(_ animated: Bool) {
        print("List&LikeView")
    }
    func configUI() {
        self.noItemStackView.isHidden = true
        self.noItemTitleLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 15), align: .center, text: "sorry")
        self.noItemDesLabel.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 14), align: .center, text: "noItem")
        self.collectionView.register(UINib(nibName: "ImageCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ImageCollectionViewCell")
        self.collectionView.backgroundColor = UIColor(named: "BackGroundColor")
        if #available(iOS 10.0, *) {
            self.collectionView.refreshControl = refreshControl
        } else {
            self.collectionView.addSubview(refreshControl)
        }
        self.refreshControl.addTarget(self, action: #selector(self.refreshAct), for: .valueChanged)
        self.loadData()
    }
    @objc func refreshAct() {
        self.offset = 0
        self.isFound = true
        self.itemModel.removeAll()
        self.likedModel.removeAll()
        self.collectionView.reloadData()
        self.loadData()
    }
    override func viewWillAppear(_ animated: Bool) {
        self.offset = 0
        self.isFound = true
        self.loadData()
    }
    func loadData() {
        var type = ""
        if self.view.tag == 0 {
            type = "moreitems"
        }
        else {
            type = "liked"
        }
        self.refreshControl.beginRefreshing()
        self.viewModel.getItems(type: type, price: "", search_key: "", category_id: "", subcategory_id: "", user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "", item_id: "", seller_id: self.userId, sorting_id: "1", offset: "\(self.offset)", limit: "50", posted_within: "", distance: "", distance_type: "", lang_type: DEFAULT_LANGUAGE_CODE, filters: "", product_condition: "", child_category_id: "", lon: "", lat: "", onSuccess: { (success) in
            
            self.bottomLoader.stopAnimating()
            if !success {
                self.isFound = false
                if self.offset == 0 {
                    if type == "moreitems"{
                        self.itemModel.removeAll()
                    }else{
                        self.likedModel.removeAll()
                    }
                }
                let itemCount = type == "moreitems" ? self.itemModel.count : self.likedModel.count
                if itemCount == 0 {
                    self.noItemStackView.isHidden = false
                }
                else {
                    self.noItemStackView.isHidden = true
                }
            }
            else {
                if self.offset == 0 {
                    if type == "moreitems"{
                        self.itemModel.removeAll()
                    }else{
                        self.likedModel.removeAll()
                    }
                }
                if self.viewModel.getItemModel?.result != nil {
                    if type == "moreitems" {
                        self.itemModel += self.viewModel.getItemModel!.result.items
                    }
                    else {
                        self.likedModel += self.viewModel.getItemModel!.result.items
                    }
                }
                else {
                    self.isFound = false
                }
                let itemCount = type == "moreitems" ? self.itemModel.count : self.likedModel.count
                if itemCount == 0 {
                    self.noItemStackView.isHidden = false
                }
                else {
                    self.noItemStackView.isHidden = true
                }
            }
            self.refreshControl.endRefreshing()
            self.bottomLoader.stopAnimating()
            self.collectionView.reloadData()
        }) { (failure) in
            self.refreshControl.endRefreshing()
            self.bottomLoader.stopAnimating()
            self.collectionView.reloadData()
            Utility.shared.stopAnimation(viewController: self)
        }
    }
}
extension ListAndLikeViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.view.tag == 0 ? self.itemModel.count : self.likedModel.count
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ImageCollectionViewCell", for: indexPath) as! ImageCollectionViewCell
        if self.view.tag == 0 && self.itemModel.count > indexPath.row {
            let item = self.itemModel[indexPath.row]
            cell.loadData(item, at: indexPath.row)
            cell.dateButton.isHidden = true
            cell.likeButton.isHidden = true
            if indexPath.row == (self.itemModel.count - 1) && self.isFound && self.itemModel.count >= 20 {
                self.offset = self.itemModel.count
                self.bottomLoader.startAnimating()
                self.loadData()
            }
        }
        else if self.likedModel.count > indexPath.row {
            let item = self.likedModel[indexPath.row]
            cell.loadData(item, at: indexPath.row)
            cell.dateButton.isHidden = true
            if indexPath.row == (self.likedModel.count - 1) && self.isFound && self.likedModel.count >= 20 {
                self.offset = self.likedModel.count
                self.bottomLoader.startAnimating()
                self.loadData()
            }
        }
        
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let widthMode = floor((self.collectionView.frame.width - 24) / 2)
        let heightMode = widthMode + 96
        return CGSize(width: widthMode, height: heightMode)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let pageObj = ItemDetailsViewController()
        if self.view.tag == 0 {
            guard self.itemModel.indices.contains(indexPath.row) else { return }
            pageObj.itemDetails = self.itemModel[indexPath.row]
        }
        else {
            guard self.likedModel.indices.contains(indexPath.row) else { return }
            pageObj.itemDetails = self.likedModel[indexPath.row]
        }
        self.delegate.navigationController.pushViewController(pageObj, animated: true)
    }
}
