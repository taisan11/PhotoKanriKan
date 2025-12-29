//
//  ContentView.swift
//  PhotoKanriKan
//
//  Created by taisan11 on 2025/12/29.
//

import SwiftUI
import PhotosUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [PhotoItem]
    @State private var selectedItem: PhotosPickerItem? = nil
    
    private let fileManager = ImageFileManager.shared
    
    // 明示初期化で@Queryのデフォルトを設定
    init(items _: [PhotoItem] = []) {
        _items = Query()
    }
    
    private var sortedItems: [PhotoItem] {
        items.sorted { ($0.captureAt ?? $0.createdAt) > ($1.captureAt ?? $1.createdAt) }
    }
    
    var body: some View {
        ZStack {
            VStack {
                if items.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("画像を追加してください")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text("下のボタンから写真を選択してください")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(sortedItems) { item in
                                ImageRowView(
                                    item: item,
                                    onPublicToggle: {
                                        togglePublicStatus(for: item)
                                    },
                                    onDelete: {
                                        delete(item: item)
                                    }
                                )
                            }
                        }
                        .padding()
                    }
                }
                
                Divider()
                
                HStack(spacing: 16) {
                    PhotosPicker(
                        selection: $selectedItem,
                        matching: .images,
                        label: {
                            Label("写真追加", systemImage: "photo.on.rectangle")
                        }
                    )
                    .buttonStyle(.bordered)
                    .onChange(of: selectedItem) { oldValue, newValue in
                        Task {
                            if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                let uuid = UUID()
                                let ext = fileManager.detectImageExtension(from: data)
                                let filename = "\(uuid.uuidString).\(ext)"
                                // 私的保存
                                fileManager.saveToPrivate(data: data, filename: filename)
                                // EXIF撮影日時
                                let capture = fileManager.extractCaptureDate(from: data)
                                // メタデータ保存（並び替え用createdAtは撮影日時優先）
                                let newItem = PhotoItem(uuid: uuid, isPublic: false, createdAt: capture ?? Date(), captureAt: capture, filename: filename)
                                modelContext.insert(newItem)
                                try? modelContext.save()
                                selectedItem = nil
                            }
                        }
                    }
                    
                    if !items.isEmpty {
                        Button(action: {
                            // すべて削除
                            for item in items {
                                fileManager.deletePublicFiles(for: item.filename)
                                fileManager.deletePrivateFile(for: item.filename)
                                modelContext.delete(item)
                            }
                            try? modelContext.save()
                        }) {
                            Label("すべて削除", systemImage: "trash.fill")
                        }
                        .buttonStyle(.bordered)
                        .foregroundColor(.red)
                    }
                    
                    Spacer()
                }
                .padding()
            }
        }
        .navigationTitle("画像管理官")
        .onAppear { }
    }
    
    // MARK: - ヘルパーメソッド
    
    private func togglePublicStatus(for item: PhotoItem) {
        item.isPublic.toggle()
        fileManager.syncPublicFile(for: item)
        try? modelContext.save()
    }
    
    private func delete(item: PhotoItem) {
        fileManager.deletePublicFiles(for: item.filename)
        fileManager.deletePrivateFile(for: item.filename)
        modelContext.delete(item)
        try? modelContext.save()
    }
}