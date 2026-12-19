//
//  loanTests.swift
//  loanTests
//
//  Created by Marcus Isinger on 2024-09-20.
//

import Testing
@testable import loan
import Foundation

struct loanTests {
    //
    var batteryLevel: NSNumber
    
    // setup
    init() async throws {
      batteryLevel = 100
    }

    @Test("example test case") func example() async throws {
        
        var loan = Loan(
            id: UUID(uuidString: "12345678-1234-1234-1234-123456789012")!,
            title: "Test",
            size: 10_000,
            interest: 2.0,
            years: 10)
        
        print(String(format: "%.2f %%", loan.interest))
        
        #expect(loan.interestFraction == 2.0 / 100.0, "Interest should be 2.0%")
        
        let firstMonthly = 10_000 / 10 / 12 + 10_000 * 0.02 / 12
        #expect(firstMonthly == loan.firstMonthly, "First monthly payment should be \(firstMonthly)")
        
        print(String(format:"%.2f / month", loan.firstMonthly))
    }

}
