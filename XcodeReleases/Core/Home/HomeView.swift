//
//  HomeView.swift
//  XcodeReleases
//
//  Created by BenjiLoya on 25.09.2025.
//

import SwiftUI
import Observation

// MARK: - Data layer (async/await)
protocol DataServiceProtocol {
    func getData() async throws -> [XcodeReleaseModel]
}

final class ProductionDataService: DataServiceProtocol {
    let url: URL
    init(url: URL = URL(string: "https://xcodereleases.com/data.json")!) {
        self.url = url
    }
    func getData() async throws -> [XcodeReleaseModel] {
        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode([XcodeReleaseModel].self, from: data)
    }
}

final class MockDataService: DataServiceProtocol {
    let testData: [XcodeReleaseModel]
    init(data: [XcodeReleaseModel]? = nil) {
        self.testData = data ?? [
            XcodeReleaseModel(
                name: "Xcode (Apple Silicon)",
                version: .init(build: "17A321", number: "26.0"),
                date: .init(day: 9, month: 9, year: 2025),
                links: .init(
                    download: .init(architectures: ["arm64"],
                                    url: "https://download.developer.apple.com/Developer_Tools/Xcode_26_Release_Candidate/Xcode_26_Release_Candidate_Apple_silicon.xip"),
                    notes: .init(url: "https://developer.apple.com/documentation/xcode-release-notes/xcode-26-release-notes")
                ),
                requires: "15.6",
                sdks: nil,
                checksums: .init(sha1: "a34d15dbce643221898b26673e6872b84cec9191")
            )
        ]
    }
    func getData() async throws -> [XcodeReleaseModel] {
        // имитируем асинхронность (современный API Duration)
        try? await Task.sleep(for: .seconds(2))
        return testData
    }
}

// MARK: - UI (task + refreshable)
struct HomeView: View {
    @State private var vm: XcodeViewModel
    
    init(dataService: DataServiceProtocol = ProductionDataService()) {
        _vm = State(initialValue: XcodeViewModel(dataService: dataService))
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if let err = vm.errorText {
                    VStack(spacing: 12) {
                        Text("Ошибка: \(err)")
                            .foregroundColor(.red)
                        Button("Повторить") {
                            Task { await vm.load() }
                        }
                    }
                } else if vm.isLoading && vm.releases.isEmpty {
                    ProgressView("Загрузка…")
                } else {
                    List {
                        ForEach(vm.releases) { rel in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(rel.displayVersion)
                                    .font(.headline)
                                if let d = rel.displayDate {
                                    Text(d.formatted(date: .abbreviated, time: .omitted))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                if !rel.architectures.isEmpty {
                                    Text("Arch: \(rel.architectures.joined(separator: ", "))")
                                        .font(.footnote)
                                }
                                if let url = rel.downloadURL {
                                    Link("Скачать", destination: url)
                                        .font(.footnote.weight(.semibold))
                                }
                            }
                            .padding(.vertical, 4)
                            .onAppear {
                                vm.loadMoreIfNeeded(currentItem: rel)
                            }
                        }
                        
                        if vm.isLoadingMore {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                        }
                    }
                    .animation(.default, value: vm.releases.count)
                }
            }
            .navigationTitle("Xcode Releases")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if vm.isLoading {
                        ProgressView()
                    }
                }
            }
        }
        // первая загрузка
        .task { await vm.load() }
        // pull-to-refresh
        .refreshable { await vm.load() }
    }
}

// MARK: - Previews
#Preview {
    HomeView(dataService: MockDataService())
}

