//
//  Item.swift
//  C.C.M.P.
//
//  Created by Dimitri Lupescu on 9/29/25.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
