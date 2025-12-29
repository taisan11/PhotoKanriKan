//
//  ImageFileManager.swift
//  PhotoKanriKan
//
//  Created by taisan11 on 2025/12/29.
//

import Foundation
import UIKit
import SwiftData
import ImageIO

class ImageFileManager {
    static let shared = ImageFileManager()
    
    private init() {}
    
    // MARK: - ディレクトリ管理
    
    func getDocumentsPublicDirectory() -> URL {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let publicDirectory = documentsDirectory.appendingPathComponent("PublicImages", isDirectory: true)
        
        if !FileManager.default.fileExists(atPath: publicDirectory.path) {
            try? FileManager.default.createDirectory(at: publicDirectory, withIntermediateDirectories: true)
        }
        
        return publicDirectory
    }
    
    func getLibraryPrivateDirectory() -> URL {
        let libraryDirectory = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
        let privateDirectory = libraryDirectory.appendingPathComponent("PrivateImages", isDirectory: true)
        if !FileManager.default.fileExists(atPath: privateDirectory.path) {
            try? FileManager.default.createDirectory(at: privateDirectory, withIntermediateDirectories: true)
        }
        return privateDirectory
    }
    
    func privateURL(for filename: String) -> URL {
        getLibraryPrivateDirectory().appendingPathComponent(filename)
    }
    
    func publicURL(for filename: String) -> URL {
        getDocumentsPublicDirectory().appendingPathComponent(filename)
    }
    
    // MARK: - EXIF/Type ユーティリティ
    
    func detectImageExtension(from data: Data) -> String {
        guard let src = CGImageSourceCreateWithData(data as CFData, nil),
              let type = CGImageSourceGetType(src) as String? else { return "jpg" }
        switch type {
        case "public.heic": return "heic"
        case "public.jpeg": return "jpg"
        case "public.png": return "png"
        default: return "jpg"
        }
    }
    
    func extractCaptureDate(from data: Data) -> Date? {
        guard let src = CGImageSourceCreateWithData(data as CFData, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any] else { return nil }
        let exif = props[kCGImagePropertyExifDictionary] as? [CFString: Any]
        let tiff = props[kCGImagePropertyTIFFDictionary] as? [CFString: Any]
        // EXIF DateTimeOriginal: "yyyy:MM:dd HH:mm:ss"
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
        if let original = exif?[kCGImagePropertyExifDateTimeOriginal] as? String,
           let date = formatter.date(from: original) { return date }
        if let digitized = exif?[kCGImagePropertyExifDateTimeDigitized] as? String,
           let date = formatter.date(from: digitized) { return date }
        if let tiffDT = tiff?[kCGImagePropertyTIFFDateTime] as? String,
           let date = formatter.date(from: tiffDT) { return date }
        return nil
    }
    
    // MARK: - 保存/読み込み
    
    func saveToPrivate(data: Data, filename: String) {
        let url = privateURL(for: filename)
        try? data.write(to: url)
    }
    
    func loadImageFromPrivate(filename: String) -> UIImage? {
        let url = privateURL(for: filename)
        if let data = try? Data(contentsOf: url) {
            return UIImage(data: data)
        }
        return nil
    }
    
    // MARK: - 公開画像ファイルの同期（SwiftDataの保存を前提）
    
    func syncPublicFile(for item: PhotoItem) {
        let source = privateURL(for: item.filename)
        let dest = publicURL(for: item.filename)
        if item.isPublic {
            if let data = try? Data(contentsOf: source) {
                try? data.write(to: dest)
            }
        } else {
            try? FileManager.default.removeItem(at: dest)
        }
    }
    
    func deletePublicFiles(for filename: String) {
        let fileURL = publicURL(for: filename)
        try? FileManager.default.removeItem(at: fileURL)
    }
    
    func deleteAllPublicFiles() {
        let publicDir = getDocumentsPublicDirectory()
        try? FileManager.default.removeItem(at: publicDir)
    }
    
    func deletePrivateFile(for filename: String) {
        let fileURL = privateURL(for: filename)
        try? FileManager.default.removeItem(at: fileURL)
    }
}
