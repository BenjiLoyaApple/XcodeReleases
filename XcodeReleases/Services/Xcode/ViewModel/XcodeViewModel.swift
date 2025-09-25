//
//  XcodeViewModel.swift
//  XcodeReleases
//
//  Created by BenjiLoya on 25.09.2025.
//

import Foundation
import Observation

@MainActor
@Observable
final class XcodeViewModel {
    var releases: [XcodeReleaseModel] = []
    var errorText: String?
    var isLoading = false
    
    private let dataService: DataServiceProtocol
    
    init(dataService: DataServiceProtocol) {
        self.dataService = dataService
    }
    
    func load() async {
        guard !isLoading else { return }
        isLoading = true
        errorText = nil
        defer { isLoading = false }
        
        do {
            let items = try await dataService.getData()
            let sorted = items.sorted { lhs, rhs in
                let l = lhs.date
                let r = rhs.date
                return (l?.year ?? 0, l?.month ?? 0, l?.day ?? 0) >
                       (r?.year ?? 0, r?.month ?? 0, r?.day ?? 0)
            }
            releases = sorted.filter { ($0.name ?? "").contains("Xcode") }
        } catch {
            errorText = error.localizedDescription
        }
    }
}
