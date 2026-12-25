//
//  HomeViewModel.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 12/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import Foundation

class HomeViewModel {
    
    var getItemModel: GetItemsModel?
    
    public func getItems(type: String,price: String,search_key: String,category_id: String,subcategory_id:String, user_id:String,item_id:String,seller_id:String,sorting_id: String,offset: String,limit: String,posted_within: String, distance: String,distance_type:String,lang_type:String, filters:String, product_condition:String,child_category_id: String,lon: String, lat:String,search_type: String, promotionTags: String = "", search_location: String = "", city_name: String = "", product_type: String = "Active", onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {

        var parameter: [String: Any] = ["type":type, "price":price, "search_key": search_key, "category_id": category_id, "subcategory_id": (subcategory_id == "viewall" ? "" : subcategory_id), "user_id":user_id, "item_id": item_id, "seller_id": seller_id, "sorting_id": sorting_id, "offset": offset, "limit": limit, "posted_within": posted_within, "distance": distance, "distance_type": distance_type, "lang_type": lang_type, "filters": filters, "product_condition": product_condition, "child_category_id": (child_category_id == "viewall" ? "" : child_category_id), "lat": lat, "lon": lon, "search_type": search_type]
        if promotionTags != "" {
            parameter["ads"] = promotionTags
        }
        if !search_location.isEmpty {
            parameter["search_location"] = search_location
        }
        if !city_name.isEmpty {
            parameter["city_name"] = city_name
        }
        if !product_type.isEmpty {
            parameter["product_type"] = product_type
        }
    
        CallParsingFunction().postDataCall(subURl: GET_ITEMS_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = GetItemsModel.init(fromJson: response)
            self.getItemModel = rootClass
            success(self.getItemModel?.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    
    public func getBanners(lat: String, lon: String, user_id: String, location: String = "", city: String = "", onSuccess success: @escaping ([BannerDatumModel], String) -> Void, onFailure failure: @escaping (String) -> Void) {
        var parameter: [String: Any] = [
            "lat": lat.isEmpty ? "null" : lat,
            "lon": lon.isEmpty ? "null" : lon,
            "user_id": user_id.isEmpty ? "null" : user_id
        ]
        if !location.isEmpty { parameter["location"] = location }
        if !city.isEmpty { parameter["city"] = city }
        CallParsingFunction().postDataCall(subURl: FINDUSER_BANNER, params: parameter, onSuccess: { (response) in
            print("Banner Response: \(response)")
            let statusStr = response["status"].stringValue.lowercased()
            let isSuccess = response["status"].boolValue || statusStr == "true" || statusStr == "1"
            let bannerStatus = response["banner"].stringValue
            var banners = [BannerDatumModel]()
            if isSuccess || !response["bannerData"].arrayValue.isEmpty {
                let bannerDataArray = response["bannerData"].arrayValue
                for bannerDataJson in bannerDataArray {
                    let value = BannerDatumModel(fromJson: bannerDataJson)
                    banners.append(value)
                }
            }
            success(banners, bannerStatus)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
}
