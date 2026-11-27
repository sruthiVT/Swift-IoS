import SwiftUI

struct DashboardView: View {

    @StateObject private var viewModel = InvoiceViewModel()

    var totalInvoices: Int {
        viewModel.invoices.count
    }

    var pendingAmount: Double {
        viewModel.invoices
            .filter { $0.currentStatus == .pending || $0.currentStatus == .overdue }
            .reduce(0) { $0 + $1.amount }
    }

    var paidInvoices: Int {
        viewModel.invoices.filter { $0.currentStatus == .paid }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    Text("Dashboard")
                        .font(.largeTitle)
                        .bold()

                    Text("Welcome back!")
                        .foregroundColor(.secondary)

                    // Summary cards
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ],
                        spacing: 15
                    ) {
                        summaryCard(
                            title: "Total Invoices",
                            value: "\(totalInvoices)",
                            symbol: "doc.text",
                            color: .blue
                        )

                        summaryCard(
                            title: "Pending Amount",
                            value: String(format: "₹%.2f", pendingAmount),
                            symbol: "clock",
                            color: .orange
                        )

                        summaryCard(
                            title: "Paid Invoices",
                            value: "\(paidInvoices)",
                            symbol: "checkmark.circle",
                            color: .green
                        )
                    }

                    // Recent invoices
                    HStack {
                        Text("Recent Invoices")
                            .font(.title2)
                            .bold()

                        Spacer()

                        NavigationLink("View All") {
                            InvoiceListView(viewModel: viewModel)
                        }
                    }

                    if viewModel.invoices.isEmpty {
                        Text("No invoices available yet.")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        ForEach(viewModel.invoices.suffix(5).reversed()) { invoice in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(invoice.invoiceTitle)
                                    .font(.headline)

                                Text(invoice.clientName)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                HStack {
                                    Text(String(format: "₹%.2f", invoice.amount))
                                        .fontWeight(.semibold)

                                    Spacer()

                                    Text(invoice.currentStatus.rawValue)
                                        .font(.caption)
                                        .padding(6)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(6)
                                }
                            }
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink {
                        InvoiceListView(viewModel: viewModel)
                    } label: {
                        Image(systemName: "list.bullet")
                    }
                }
            }
        }
    }

    // Dashboard summary card
    func summaryCard(
        title: String,
        value: String,
        symbol: String,
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(.title2)
                .bold()

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}
