import SwiftUI

struct BillRow: View {
    @Environment(\.dismiss) private var dismiss
    let bill: Bill
    
    var body: some View {
        VStack {
            HStack {
                Text(isSwedish ? "År:" : "Year:").frame(maxWidth: .infinity, alignment: .leading)
                Text(String(bill.year + cur_year)).bold()
            }
            HStack {
                Text(isSwedish ? "Skuld:" : "Owed:").frame(maxWidth: .infinity, alignment: .leading)
                Text(bill.owed, format: .currency(code: Locale.current.currency?.identifier ?? "USD")
                    .grouping(.automatic)
                    .precision(.fractionLength(0))
                )
                .frame(maxWidth: .infinity, alignment: .trailing).bold()            }
            HStack {
                Text(isSwedish ? "Betalt i år:" : "Paid annually").frame(maxWidth: .infinity, alignment: .leading)
                Text(bill.due, format: .currency(code: Locale.current.currency?.identifier ?? "USD")
                    .grouping(.automatic)
                    .precision(.fractionLength(0))
                )
                .frame(maxWidth: .infinity, alignment: .trailing).bold()
            }

            HStack {
                Text(isSwedish ? "Ränta / mån:" : "Monthly interest:").frame(maxWidth: .infinity, alignment: .leading)
                Text(bill.monthlyInterest, format: .currency(code: Locale.current.currency?.identifier ?? "USD")
                    .grouping(.automatic)
                    .precision(.fractionLength(0))
                )
                .frame(maxWidth: .infinity, alignment: .trailing).bold()
            }
            HStack {
                Text(isSwedish ? "Amortering / mån:" : "Monthly mortgage:").frame(maxWidth: .infinity, alignment: .leading)
                Text(bill.monthlyMortgage, format: .currency(code: Locale.current.currency?.identifier ?? "USD")
                    .grouping(.automatic)
                    .precision(.fractionLength(0))
                )
                .frame(maxWidth: .infinity, alignment: .trailing).bold()
            }

        }
    }
}

struct BillRow_Previews: PreviewProvider {
    static var previews: some View {
        BillRow(bill: Bill(owed: 10_000, due: 1000, year: 1, monthlyInterest: 100, monthlyMortgage: 400))
    }
}
