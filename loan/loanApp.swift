import SwiftUI
import TipKit

@main
struct loanApp: App {
    @AppStorage("hasShownOnboarding") var hasShownOnboarding = false
    
    @StateObject private var loanData = LoanData()
    
    var body: some Scene {
        
        let displayFirstSheetBinding = Binding<Bool>(
            get: {
                if hasShownOnboarding {
                    return false
                }  else {
                    return true
                }
            },
            set: { newValue in 
                if newValue {
                    hasShownOnboarding = false
                }
                else
                {
                    hasShownOnboarding = true
                }
            }
        )
        
        WindowGroup {
            LoanList(loanData: loanData)
                .task {           
                    print(languageCode)
                    try? Tips.configure([
                        .displayFrequency(.hourly),
                        .datastoreLocation(.applicationDefault)
                    ])
                    loanData.load()
                }
                .sheet(isPresented: displayFirstSheetBinding) {
                    OnboardingView(model: OnboardingViewModel(type: .start), dismissal: displayFirstSheetBinding)
                        .onDisappear {
                            hasShownOnboarding = true
                        }
                }
                .onChange(of: loanData.loans) {
                    loanData.save()
                }
        }
    }
}
