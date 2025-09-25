//
//  ContentView.swift
//  XcodeReleases
//
//  Created by BenjiLoya on 25.09.2025.
//


import SwiftUI

struct OnBoardingView: View {
    @Environment(AppState.self) private var root
    
    var body: some View {
            DrawOnSymbolEffectExample(tint: .blue, data: [
                /// YOUR CUSTOM DATA HERE
                .init(
                    name: "chart.bar.xaxis.ascending",
                    title: "Categorized Expenses",
                    subtitle: "Categorize your expenses to see\n where your money is going",
                    preDelay: 0.3
                ),
                .init(
                    name: "magnifyingglass.circle",
                    title: "Search for Expenses",
                    subtitle: "Search for your expenses\nby account or category",
                    preDelay: 1.6
                ),
                .init(
                    name: "square.and.arrow.up",
                    title: "Export Your Data",
                    subtitle: "Now you can export your\nexpense data to PDF or CSV",
                    symbolSize: 65,
                    preDelay: 1.2
                ),
            ]) {
                onFinishButtonPressed()
            }
    }
    
    func onFinishButtonPressed() {
        // other logic to complete onboarding
        root.updateViewState(showTabBarView: true)
    }
}

struct DrawOnSymbolEffectExample: View {
    var tint: Color = .blue
    var buttonTitle: String = "Start Your Journey"
    var loopDelay: CGFloat = 1
    @State var data: [SymbolData]
    var onTap: () -> ()
    @State private var currentIndex: Int = 0
    @State private var isDisappeared: Bool = false
    var body: some View {
        VStack(spacing: 25) {
            
            Spacer(minLength: 0)
            
            ZStack {
                ForEach(data) { symbolData in
                    if symbolData.drawOn {
                        Image(systemName: symbolData.name)
                            .font(.system(size: symbolData.symbolSize, weight: .regular))
                            .foregroundStyle(.white)
                            .transition(.symbolEffect(.drawOn.individually))
                    }
                }
            }
            .frame(width: 120, height: 120)
            .background {
                RoundedRectangle(cornerRadius: 35, style: .continuous)
                    .fill(tint.gradient)
            }
            .geometryGroup()
            .padding(.top, 30)
            
            /// Title & Subtitle With Numeric Content Transition Effect
            VStack(spacing: 6) {
                Text(data[currentIndex].title)
                    .font(.title2)
                    .lineLimit(1)
                
                Text(data[currentIndex].subtitle)
                    .font(.callout)
                    .foregroundStyle(.gray)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .contentTransition(.numericText())
            .animation(.snappy(duration: 1, extraBounce: 0), value: currentIndex)
            .fontDesign(.rounded)
            .frame(maxWidth: 300)
            .frame(height: 80)
            .geometryGroup()
            
            Spacer(minLength: 0)
            
            /// Continue Button
            Button(action: onTap) {
                Text(buttonTitle)
                    .fontWeight(.semibold)
                    .frame(maxWidth: 300)
                    .padding(.vertical, 6)
            }
            .tint(tint.opacity(0.7))
            .buttonStyle(.glassProminent)
        }
        .task {
            await loopSymbols()
        }
        .onDisappear {
            isDisappeared = true
        }
    }
    
    private func loopSymbols() async {
        for index in data.indices {
            await loopSymbol(index)
        }
        
        guard !isDisappeared else { return }
        /// Delay to finish the final Draw-off effect
        try? await Task.sleep(for: .seconds(loopDelay))
        await loopSymbols()
    }
    
    private func loopSymbol(_ index: Int) async {
        let symbolData = data[index]
        /// Applying Pre-Delay
        try? await Task.sleep(for: .seconds(symbolData.preDelay))
        /// Drawing Symbol
        data[index].drawOn = true
        /// Updating Current Index
        currentIndex = index
        /// Applying Post-Delay
        try? await Task.sleep(for: .seconds(symbolData.postDelay))
        /// Removing Symbol
        data[index].drawOn = false
    }
    
    struct SymbolData: Identifiable {
        var id: UUID = UUID()
        /// Properties
        var name: String
        var title: String
        var subtitle: String
        var symbolSize: CGFloat = 70
        var preDelay: CGFloat = 1
        var postDelay: CGFloat = 2
        fileprivate var drawOn: Bool = false
    }
}

#Preview {
    OnBoardingView()
        .environment(AppState())
}
