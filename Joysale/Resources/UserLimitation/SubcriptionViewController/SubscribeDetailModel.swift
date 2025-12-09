//
//  SubscribeDetailModel.swift
//  Joysale_Swift
//
//  Created by MAC pro 2.9Ghz on 08/12/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import Foundation
import SwiftyJSON


class SubscribeDetailModel{

var result : [SubscribtionStatusResultModel]!
var status : Bool!

 
init(fromJson json: JSON!){
    if json.isEmpty{
        return
    }
    result = [SubscribtionStatusResultModel]()
    let resultArray = json["result"].arrayValue
    for resultJson in resultArray{
        let value = SubscribtionStatusResultModel(fromJson: resultJson)
        result.append(value)
    }
    status = json["status"].boolValue
}
 
}
  
 class SubscribtionStatusResultModel{

    var paidAmount : Int!
    var status : String!
    var totalPost : String!
    var transactionId : String!

   
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        paidAmount = json["paid_amount"].intValue
        status = json["status"].stringValue
        totalPost = json["total_post"].stringValue
        transactionId = json["transaction_id"].stringValue
    }
 
    
}
