//
//  HomeView.swift
//  XcodeReleases
//
//  Created by BenjiLoya on 25.09.2025.
//

import SwiftUI

// MARK: - UI (task + refreshable)
struct HomeView: View {
    @Environment(\.dismiss) var dismiss
    @State private var showInfo = false
    @State private var showSettings = false
    @Namespace private var infoSpace
    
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
                        ForEach(vm.releases, id: \.id) { rel in
                            // ✅ Навигация на детальный экран
                            NavigationLink(value: rel) {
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
                                    if rel.downloadURL != nil {
                                        Text("Подробнее…")
                                            .font(.footnote.weight(.semibold))
                                            .foregroundColor(.blue)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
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
            .navigationTitle("Xcode")
            .navigationSubtitle("Releases")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                        Button {
                            showSettings.toggle()
                        } label: {
                            Label("Help", systemImage: "questionmark")
                        }
                }
                
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Draw", systemImage: "pencil") { }
                    Button("Erase", systemImage: "eraser") { }
                }
                
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
                ToolbarItem(placement: .topBarTrailing) {
                    Button("info", systemImage: "info") {
                        showInfo.toggle()
                    }
                }
                .matchedTransitionSource(id: "info", in: infoSpace)
                
                ToolbarItem(placement: .bottomBar) {
                    Button("New", systemImage: "plus") { }
                }
            }
            .sheet(isPresented: $showInfo) {
                InfoView()
                    .presentationDetents([.medium, .large])
                    .navigationTransition(.zoom(sourceID: "info", in: infoSpace))
            }
            .fullScreenCover(isPresented: $showSettings) {
                SettingsView()
            }
            // ✅ Здесь мы объявляем, куда ведёт NavigationLink
            .navigationDestination(for: XcodeReleaseModel.self) { release in
                ReleaseDetailView(release: release)
            }
        }
        // первая загрузка
        .task {
            await vm.load()
        }
        // pull-to-refresh
        .refreshable {
            await vm.load()
        }
    }
}

// MARK: - Детальный экран
struct ReleaseDetailView: View {
    let release: XcodeReleaseModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(release.displayVersion)
                    .font(.largeTitle)
                    .bold()
                
                if let date = release.displayDate {
                    Text("Дата релиза: \(date.formatted(date: .abbreviated, time: .omitted))")
                        .font(.headline)
                }
                
                if !release.architectures.isEmpty {
                    Text("Архитектуры: \(release.architectures.joined(separator: ", "))")
                        .font(.subheadline)
                }
                
                if let url = release.downloadURL {
                    Link("Скачать Xcode", destination: url)
                        .font(.body.weight(.semibold))
                        .foregroundColor(.blue)
                }

                if let requires = release.requires {
                    Text("Требует: \(requires)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Релиз Xcode")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Previews
#Preview {
    HomeView(dataService: MockDataService())
}
