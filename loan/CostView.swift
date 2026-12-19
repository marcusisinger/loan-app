import SwiftUI
import Charts

struct CostView: View {
    @Environment(\.dismiss) private var dismiss
    let cost: Cost
    
    var body: some View {
            List {
                Chart(cost.getPlotPoints(), id: \.0) { series in
                    ForEach(series.1) {
                        BarMark(
                            x: .value(isSwedish ? "År" : "Year", $0.x),
                            y: .value(isSwedish ? "Kostnad" : "Cost", $0.y),
                            width: 19.0
                        )
                    }
                    .foregroundStyle(by: .value("Typ", series.0))
                }.aspectRatio(1.5, contentMode: .fit)
                    .chartXAxisLabel(isSwedish ? "År" : "Year")
                .chartYAxisLabel() {
                    Text(isSwedish ? "kr/mån" : "/month")
                }
                .chartScrollableAxes(.horizontal)
                .chartXVisibleDomain(length: 10)
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
                .chartXAxis {
                    AxisMarks(
                        values: Array(cost.getMinYear()...cost.getMaxYear())
                    )
                }
                .padding()
                
                Section(header: Text(isSwedish ? "Betalningsschema för samtliga lån" : "Amortization schedule for all loans"),
                        content: {
                    ForEach(cost.getTotalBill()) { bill in
                        BillRow(bill: bill)
                    }
                })
            }
            .navigationTitle(isSwedish ? "Årlig kostnad" : "Yearly cost")
            .navigationBarTitleDisplayMode(.inline)
    
    }
}

struct LoanChart_Previews: PreviewProvider {
    static var previews: some View {
        CostView(cost: Cost(bills: [Bill.example]))
    }
}
