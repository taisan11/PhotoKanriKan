//
//  schema.swift
//  PhotoKanriKan
//
//  Created by taisan11 on 2025/12/29.
//

import Foundation
import SwiftData

@Model
final class PhotoItem {
    var uuid: UUID
    var isPublic: Bool
    var createdAt: Date
    var captureAt: Date?
    var filename: String
    
    init(uuid: UUID = UUID(), isPublic: Bool = false, createdAt: Date = Date(), captureAt: Date? = nil, filename: String) {
        self.uuid = uuid
        self.isPublic = isPublic
        self.createdAt = createdAt
        self.captureAt = captureAt
        self.filename = filename
    }
    
    var shortId: String { String(uuid.uuidString.prefix(8)) }
}
