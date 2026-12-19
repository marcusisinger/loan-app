import SwiftUI

precedencegroup PowerPrecedence { higherThan: MultiplicationPrecedence }
infix operator ** : PowerPrecedence
func ** (radix: Double, power: Int) -> Double {
    return pow(Double(radix), Double(power))
}


enum Selection: Hashable {
    case loan(id: Loan.ID)
    case cost(id: Cost.ID)
}

struct PlotPoint: Identifiable {
    var id = UUID()
    let x: Int
    let y: Double
}

struct Cost: Identifiable, Hashable, Codable {
    var id = UUID()
    let bills: [Bill]
    
    func getMonthlyInterest(_ year: Int = 1) -> Double {
        return bills.filter() { $0.year == year }.reduce(0) { $0 + $1.monthlyInterest}
    }
    
    func getMonthlyMortgage(_ year: Int = 1) -> Double {
        return bills.filter() { $0.year == year }.reduce(0) { $0 + $1.monthlyMortgage}
    }
    
    func getMonthlyTotal(_ year: Int = 1) -> Double {
        return getMonthlyInterest(year) + getMonthlyMortgage(year)
    }
    
    func getPlotPoints() -> [(String, [PlotPoint])] {
        var pointsInterest: [PlotPoint] = []
        var pointsMortgage: [PlotPoint] = []
        //var pointsTotal: [PlotPoint] = []

        let sortedBills = bills.sorted(){$0.year < $1.year} 
        let minYear = sortedBills.first?.year ?? 0
        let maxYear = sortedBills.last?.year ?? 50
        let years = minYear...maxYear
        for year in years {
            let interest = self.getMonthlyInterest(year)
            let mortgage = self.getMonthlyMortgage(year)
            //let total = self.getMonthlyTotal(year)
            pointsInterest.append(PlotPoint(x: year, y: interest))
            pointsMortgage.append(PlotPoint(x: year, y: mortgage))
            //pointsTotal.append(PlotPoint(x: year, y: total))
        }
        return [(type: isSwedish ? "ränta" : "interest", data: pointsInterest),
                (type: isSwedish ? "amortering" : "mortgage", data: pointsMortgage)]
                //(type: "total", data: pointsTotal)]
    }
    
    func getMinYear() -> Int {
        let sortedBills = bills.sorted(){$0.year < $1.year} 
        let minYear = sortedBills.first?.year ?? 1
        return minYear
    }
    
    func getMaxYear() -> Int {
        let sortedBills = bills.sorted(){$0.year < $1.year} 
        let maxYear = sortedBills.last?.year ?? 50
        return maxYear
    }
    
    func getTotalBill() -> [Bill] {
        var billTotals: [Bill] = []
        
        let sortedBills = bills.sorted(){$0.year < $1.year} 
        let minYear = sortedBills.first?.year ?? 1
        let maxYear = sortedBills.last?.year ?? 50
        let years = minYear...maxYear
        for year in years {
            let billsThisYear = bills.filter({ $0.year == year})
            billTotals.append(
                Bill(
                    owed: billsThisYear.reduce(0){ $0 + $1.owed}, 
                    due: billsThisYear.reduce(0){ $0 + $1.due}, 
                    year: year, 
                    monthlyInterest: billsThisYear.reduce(0){ $0 + $1.monthlyInterest}, 
                    monthlyMortgage: billsThisYear.reduce(0){ $0 + $1.monthlyMortgage}
                )
            )
        }
        return billTotals
    }
}

struct Bill: Identifiable, Hashable, Codable {
    var id = UUID()
    let owed: Double // återstod av skuld
    let due: Double  // denna månads avbetalning
    let year: Int
    let monthlyInterest: Double
    let monthlyMortgage: Double
    
    static var example = Bill(owed: 10_000, due: 1000, year: 1, monthlyInterest: 100, monthlyMortgage: 200)
}

struct Loan: Identifiable, Hashable, Codable {    
    var id = UUID()
    var symbol: String = CategorySymbols.randomName()
    var color: RGBAColor = ColorOptions.random().rgbaColor
    var title = ""
    var annuitet: Bool = false
    var size: Int? = 600_000 {
        didSet {
            if isSwedish {
                if let size = size {
                    if size == 0 {
                        self.years = 1
                    }
                    if size >= 100_000 {
                        if self.years < 3 {
                            self.years = 3
                        }
                    }
                    if size >= 500_000 {
                        if self.years < 10 {
                            self.years = 10
                        }
                    }
                    if size >= 1_000_000 {
                        if self.years < 40 {
                            self.years = 40
                            self.includeDownPayment = true
                            self.downPayment = 15
                        }
                    }
                    if size >= 2_000_000 {
                        if self.years < 50 {
                            self.years = 50
                        }
                    }
                }
                else {
                    self.years = 1
                }
            }
        }
    }
    var interest: Double = 2.0
    var years: Int = 25
    // additionals
    var deductible: Bool = false
    var showSchema: Bool = false
    var includeDownPayment: Bool = false
    var downPayment: Int = 0
    var includeRest: Bool = false
    var restPercent: Int = 0 
    var startYear: Int = cur_year
    var start: Int {
        return  startYear - cur_year
    }
    
    var amount: Int {
        if let size = size {
            return size
        }
        return 0
    }
    
    var restOwed: Int {
        if annuitet {
            return includeRest ? Int(round(Double(restPercent) / 100.0 * Double(self.amount))) : 0
        }
        else {
            return includeRest ? Int(round(Double(restPercent) / 100.0 * Double(self.owed))) : 0
        }
    }
    
    var taxDeductibleMonthly : Double {
        return deductible ? (annuitet ? totalInterestCost * 0.3 / Double(years) / 12.0 : interestFraction * Double(owed) * 0.3 / 12) : 0.0
    } 
    
    var totalInterestCost : Double {
        return paybackSchedule.reduce(0) { $0 + $1.monthlyInterest*12.0}
    }
    
    var interestFraction : Double {
        return interest / 100.0
    }
    
    var owed : Int {
        var owe = amount
        if includeDownPayment {
            owe -= Int((Double(downPayment) / 100.0) * Double(amount))
        }
        return owe
    }
    
    func owedAtYear(_ year: Int) -> Int
    {
        if year == start {
            return owed
        }
        let bills = paybackSchedule
        return Int(round(bills.first(where: { $0.year == year })?.owed ?? 0.0))
    }
    
    var paybackSchedule : [Bill] {
        var bills : [Bill] = []
        
        var leftover = Double(owed)
        var yearly = firstYearly
        
        for year in start...start+years-1 {
            if annuitet {
                let interestPart = interestFraction * leftover 
                let mortgagePart = yearly - interestPart
                leftover = leftover * (1 + interestFraction) - yearly
                if leftover < 0
                {
                    leftover = 0.0
                }
                bills.append(
                    Bill(owed: leftover, 
                         due: yearly, 
                         year: year,
                         monthlyInterest: interestPart / 12.0, 
                         monthlyMortgage: mortgagePart / 12.0))
            }
            else 
            {
                let interestPart = interestFraction * leftover 
                let mortgagePart = yearly - interestPart
                leftover = leftover * (1 + interestFraction) - yearly
                if leftover < 0
                {
                    leftover = 0.0
                }
                bills.append(
                    Bill(owed: leftover, 
                         due: yearly, 
                         year: year,
                         monthlyInterest: interestPart / 12.0, 
                         monthlyMortgage: mortgagePart / 12.0))
                yearly = interestFraction * Double(leftover) + mortgage
            }
        }
        
        return bills
    }
    
    var mortgage : Double {
        return Double(owed - restOwed) / Double(years)
    }
    
    var mortgageFraction : Double {
        return mortgage / Double(owed)
    }
    
    func monthlyAtYear(year : Int) -> Double {
        if year == start {
            return firstMonthly
        }
        let bills = paybackSchedule
        return (Double(bills.first(where: { $0.year == year })?.due ?? 0.0)) / 12.0
    }
    
    var firstMonthly : Double {
        return (firstYearly / 12.0) - taxDeductibleMonthly
    }
    
    var firstYearly : Double {
        
        let anno = (Double(owed) * (1+interestFraction)**years - Double(restOwed)) * interestFraction / ((1+interestFraction)**years - 1)
        
        return annuitet ? anno : interestFraction * Double(owed) + mortgage
    }
    
    static var example = Loan(
        symbol: "house.fill",
        title: "Hem",
        size: 3_600_000,
        interest: 1.19,
        years: 50
    )
    
    static var delete = Loan(symbol: "trash")
}
