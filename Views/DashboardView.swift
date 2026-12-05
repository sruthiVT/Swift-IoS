import SwiftUI

struct DashboardView: View {

    @StateObject private var viewModel = InvoiceViewModel()

    private let purple = Color(red: 0.40, green: 0.24, blue: 0.75)
    private let lightPurple = Color(red: 0.95, green: 0.92, blue: 1.0)
    private let backgroundColor = Color(red: 0.98, green: 0.97, blue: 1.0)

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

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 25) {

                    // Welcome Header

                    HStack {

                        VStack(alignment: .leading, spacing: 6) {

                            Text("WELCOME BACK 👋")
                                .font(.caption)
                                .fontWeight(.bold)
                                .tracking(1.5)
                                .foregroundColor(.secondary)

                            Text("Your Dashboard")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(purple)

                            Text("Manage your business finances easily.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Image(systemName: "chart.pie.fill")
                            .font(.system(size: 25))
                            .foregroundColor(purple)
                            .padding(15)
                            .background(lightPurple)
                            .clipShape(Circle())
                    }
                    .padding(.top, 12)

                    // Outstanding Balance Card

                    VStack(alignment: .leading, spacing: 18) {

                        HStack {
                            Image(systemName: "wallet.pass.fill")
                                .font(.title3)

                            Text("TOTAL OUTSTANDING")
                                .font(.caption)
                                .fontWeight(.bold)
                                .tracking(1)
                        }
                        .foregroundColor(.white.opacity(0.85))

                        Text(String(format: "₹%.2f", pendingAmount))
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)

                        HStack {

                            Label(
                                "\(totalInvoices) Total Invoices",
                                systemImage: "doc.text.fill"
                            )
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))

                            Spacer()

                            Image(systemName: "arrow.up.right")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        LinearGradient(
                            colors: [
                                purple,
                                Color(red: 0.58, green: 0.38, blue: 0.88)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(25)
                    .shadow(color: purple.opacity(0.25), radius: 12, x: 0, y: 7)

                    // Statistics

                    VStack(alignment: .leading, spacing: 14) {

                        Text("Overview")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)

                        HStack(spacing: 14) {

                            statisticCard(
                                title: "Total Invoices",
                                value: "\(totalInvoices)",
                                symbol: "doc.text.fill",
                                color: purple
                            )

                            statisticCard(
                                title: "Paid Invoices",
                                value: "\(paidInvoices)",
                                symbol: "checkmark.circle.fill",
                                color: .green
                            )
                        }
                    }

                    // Recent Invoices

                    HStack {

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Recent Invoices")
                                .font(.title3)
                                .fontWeight(.bold)

                            Text("Your latest transactions")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        NavigationLink {
                            InvoiceListView(viewModel: viewModel)
                        } label: {
                            HStack(spacing: 4) {
                                Text("View All")
                                Image(systemName: "arrow.right")
                            }
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(purple)
                        }
                    }

                    // Invoice List

                    if viewModel.invoices.isEmpty {

                        VStack(spacing: 12) {

                            Image(systemName: "doc.text.magnifyingglass")
                                .font(.system(size: 42))
                                .foregroundColor(purple)

                            Text("No invoices yet")
                                .font(.headline)

                            Text("Your recent invoices will appear here.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(30)
                        .background(Color.white)
                        .cornerRadius(22)

                    } else {

                        ForEach(viewModel.invoices.suffix(5).reversed()) { invoice in

                            HStack(spacing: 14) {

                                Image(systemName: "doc.text.fill")
                                    .font(.title2)
                                    .foregroundColor(purple)
                                    .frame(width: 48, height: 48)
                                    .background(lightPurple)
                                    .cornerRadius(15)

                                VStack(alignment: .leading, spacing: 6) {

                                    Text(invoice.invoiceTitle)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                        .lineLimit(1)

                                    Text(invoice.clientName)
                                        .font(.caption)
                                        .foregroundColor(.secondary)

                                    Text(invoice.currentStatus.rawValue)
                                        .font(.caption2)
                                        .fontWeight(.bold)
                                        .foregroundColor(statusColor(invoice))
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 5)
                                        .background(statusColor(invoice).opacity(0.12))
                                        .cornerRadius(8)
                                }

                                Spacer()

                                Text(String(format: "₹%.2f", invoice.amount))
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(purple)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                            .padding(15)
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: purple.opacity(0.06), radius: 8, x: 0, y: 3)
                        }
                    }
                }
                .padding(20)
            }
            .background(backgroundColor)
            .navigationTitle("Invoice Tracker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .navigationBarTrailing) {

                    NavigationLink {
                        InvoiceListView(viewModel: viewModel)
                    } label: {
                        Image(systemName: "list.bullet")
                            .font(.headline)
                            .foregroundColor(purple)
                    }
                }
            }
        }
        .tint(purple)
    }

    // Statistics Card

    func statisticCard(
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
                .font(.system(size: 27, weight: .bold))
                .foregroundColor(.primary)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 110, alignment: .leading)
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: purple.opacity(0.06), radius: 8, x: 0, y: 3)
    }

    // Payment Status Colors

    func statusColor(_ invoice: Invoice) -> Color {

        if invoice.currentStatus == .paid {
            return .green
        } else if invoice.currentStatus == .overdue {
            return .red
        } else {
            return .orange
        }
    }
}

