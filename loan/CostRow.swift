import SwiftUI
import TipKit

struct CostRow: View {
    
    @ScaledMetric var imageWidth: CGFloat = 40
    let cost: Cost
    @Binding var year: Double
    
    private let deductTip = DeductTip()
    
    var body: some View {
        HStack {
            Label {
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Text(cost.getMonthlyTotal(Int(round(year))), format:
                                .currency(code: Locale.current.currency?.identifier ?? "USD").precision(.fractionLength(0))).bold()
                        Text(isSwedish ? "/ mån" : " / month").font(.footnote).bold()
                        Spacer()
                        if isSwedish {
                            //Text("\(round(year), specifier: "%.0f")\([1,2,21,22,31,32,41,42].contains(Int(round(year))) ? ":a" : ":e") året").bold()
                            Text("år \(String(Int(round(year)) + cur_year))").bold()
                        }
                        else {
                            //Text("\(round(year), specifier: "%.0f")\([1,21,31,41].contains(Int(round(year))) ? ":st" : [2,22,32,42].contains(Int(round(year))) ? ":nd" : [3,23,33,43].contains(Int(round(year))) ? ":rd" : ":th") year").bold()
                            Text("year \(String(Int(round(year)) + cur_year))").bold()
                        }
                    }
                    Divider()
                    HStack {
                        Text(cost.getMonthlyInterest(Int(round(year))), format: .currency(code: Locale.current.currency?.identifier ?? "USD").precision(.fractionLength(0))).bold()
                        Text(isSwedish ? "/ mån" : " / month").font(.footnote).bold()
                        Text(isSwedish ? "i ränta" : "interest").font(.footnote)                        
                    }
                    HStack {
                        Text(cost.getMonthlyMortgage(Int(round(year))), format: .currency(code: Locale.current.currency?.identifier ?? "USD").precision(.fractionLength(0))).bold()
                        Text(isSwedish ? "/ mån" : " / month").font(.footnote).bold()
                        Text(isSwedish ? "i amortering" : "mortgage").font(.footnote)
                    }
                    if isSwedish { // Look up Deductible for US
                        Divider()
                        HStack {
                            Spacer()
                            Text(0.3*cost.getMonthlyInterest(Int(round(year)))*12, format: .number.precision(.fractionLength(0))).font(.footnote).bold()
                            Text("kr i skatteåterbäring").font(.footnote)
                        }
                    }
                    TipView(deductTip)
                }
            } icon: {
                /*Image(systemName: "gauge.medium")
                    .foregroundStyle(Color.accentColor)
                    .padding(.trailing, 15)*/
            }
            .labelStyle(CustomLabelStyle())
        }
    }
}

struct BalanceRow_Previews: PreviewProvider {
    static var previews: some View {
        CostRow(cost: Cost(bills: [Bill.example]), year: .constant(1.0))
    }
}
