//
//  ImageRowView.swift
//  PhotoKanriKan
//
//  Created by taisan11 on 2025/12/29.
//

import SwiftUI
import SwiftData

struct ImageRowView: View {
    let item: PhotoItem
    let onPublicToggle: () -> Void
    let onDelete: () -> Void
    private let fileManager = ImageFileManager.shared
    
    var body: some View {
        HStack(spacing: 12) {
            // サムネイル
            if let uiImage = fileManager.loadImageFromPrivate(filename: item.filename) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipped()
                    .cornerRadius(8)
            } else {
                Image(systemName: "photo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.gray)
            }
            
            // 画像情報
            VStack(alignment: .leading, spacing: 4) {
                Text(item.shortId)
                    .font(.caption)
                    .foregroundColor(.gray)
                Text((item.captureAt ?? item.createdAt).formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // アクション ボタン
            HStack(spacing: 8) {
                // 公開/非公開切り替え
                Button(action: onPublicToggle) {
                    Image(systemName: item.isPublic ? "eye.fill" : "eye.slash.fill")
                        .foregroundColor(item.isPublic ? .blue : .gray)
                        .frame(width: 30, height: 30)
                }
                
                // 削除
                Button(action: onDelete) {
                    Image(systemName: "trash.fill")
                        .foregroundColor(.red)
                        .frame(width: 30, height: 30)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}