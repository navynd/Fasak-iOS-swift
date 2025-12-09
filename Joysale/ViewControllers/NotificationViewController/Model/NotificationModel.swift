//
//  NotificationModel.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 16/07/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import Foundation
import SwiftyJSON

class NotificationModel {

    var result : [NotificationResultModel]!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        result = [NotificationResultModel]()
        let resultArray = json["result"].arrayValue
        for resultJson in resultArray{
            let value = NotificationResultModel(fromJson: resultJson)
            result.append(value)
        }
        status = json["status"].boolValue
    }
}
class NotificationResultModel {

    var eventTime : Int!
    var itemId : Int!
    var itemImage : String!
    var itemTitle : String!
    var message : String!
    var type : String!
    var userId : Int!
    var userImage : String!
    var userName : String!
    var paidAmount: String!
    var promotionDays: String!
    var expireDate: String!
    var userstatus: String!
    
    // Banner Fields
    var appBannerUrl : String!
    var approveStatus : String!
    var currencyCode : String!
    var currencyMode : String!
    var currencyPosition : String!
    var currencySymbol : String!
    var endDate : String!
    var formattedPrice : String!
    var postedDate : String!
    var price : String!
    var startDate : String!
    var transactionId : String!
    var webBannerUrl : String!
    
    // Exchange Fields
    var redirectKey: String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        eventTime = json["event_time"].intValue
        itemId = json["item_id"].intValue
        itemImage = json["item_image"].stringValue
        itemTitle = json["item_title"].stringValue.html2String
        message = json["message"].stringValue
        type = json["type"].stringValue
        userId = json["user_id"].intValue
        userImage = json["user_image"].stringValue
        userName = json["user_name"].stringValue
        paidAmount = json["paid_amount"].stringValue
        promotionDays = json["promotion_days"].stringValue
        expireDate = json["expire_date"].stringValue
        userstatus = json["userstatus"].stringValue
        
        appBannerUrl = json["app_banner_url"].stringValue
        approveStatus = json["approve_status"].stringValue
        currencyCode = json["currency_code"].stringValue
        currencyMode = json["currency_mode"].stringValue
        currencyPosition = json["currency_position"].stringValue
        currencySymbol = json["currency_symbol"].stringValue
        endDate = json["end_date"].stringValue
        formattedPrice = json["formatted_price"].stringValue
        postedDate = json["posted_date"].stringValue
        price = json["price"].stringValue
        startDate = json["start_date"].stringValue
        transactionId = json["transaction_id"].stringValue
        webBannerUrl = json["web_banner_url"].stringValue
        
        redirectKey = json["redirect_key"].stringValue
    }
}
