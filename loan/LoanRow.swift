import SwiftUI

struct LoanRow: View {
    
    @ScaledMetric var imageWidth: CGFloat = 40
    
    let loan: Loan
    @Binding var year: Double
    
    var body: some View {
        HStack {
            Label {
                VStack(alignment: .leading, spacing: 5) {
                    Text(String(format:"%.2f %%", loan.interest))
                        .fontWeight(.bold)
                    
                    Text(isSwedish ? "\(loan.years) år" : loan.years < 2 ? "\(loan.years) year" : "\(loan.years) years")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: loan.symbol)
                    .foregroundStyle(Color(loan.color))
                    .padding(.trailing, 15)
            }
            .labelStyle(CustomLabelStyle())
            
        }
        .badge(Text(loan.owedAtYear(Int(year)), format: .currency(code: Locale.current.currency?.identifier ?? "USD").precision(.fractionLength(0))))
    }
}

struct CategoryRowSlim: View {
    
    @ScaledMetric var imageWidth: CGFloat = 40
    
    let loan: Loan
    
    var body: some View {
        HStack {
            Label {
                    Text(loan.title)
                        .fontWeight(.bold)
            } icon: {
                Image(systemName: loan.symbol)
                    .foregroundStyle(Color(loan.color))
                    .padding(.trailing, 15)
            }
            .labelStyle(CustomLabelStyle())
        }
        .badge( "\( Int(round(100.0*Double(abs(loan.interest))))) %")
    }
}

struct LoanRow_Previews: PreviewProvider {
    static var previews: some View {
        LoanRow(loan: Loan.example, year: .constant(1))
    }
}
