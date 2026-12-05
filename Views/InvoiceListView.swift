import SwiftUI

struct InvoiceListView: View {

    @ObservedObject var viewModel: InvoiceViewModel

    @State private var searchText = ""
    @State private var selectedCategory = "All"

    private let purple = Color(red: 0.40, green: 0.24, blue: 0.75)
    private let lightPurple = Color(red: 0.95, green: 0.92, blue: 1.0)
    private let backgroundColor = Color(red: 0.98, green: 0.97, blue: 1.0)

    var filteredInvoices: [Invoice] {

        var result = viewModel.searchInvoices(searchText)

        if selectedCategory != "All",
           let category = InvoiceCategory.allCases.first(
                where: { $0.rawValue == selectedCategory }
           ) {
            result = result.filter { $0.category == category }
        }

        return result
    }

    var body: some View {

        VStack(spacing: 18) {

            // Header

            VStack(alignment: .leading, spacing: 6) {

                Text("YOUR COLLECTION")
                    .font(.caption)
                    .fontWeight(.bold)
                    .tracking(1.5)
                    .foregroundColor(purple)

                HStack {

                    Text("All Invoices")
                        .font(.system(size: 26, weight: .bold))

                    Spacer()

                    Text("\(filteredInvoices.count) Records")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(purple)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(lightPurple)
                        .cornerRadius(12)
                }

                Text("Track and manage your payments.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 15)

            // Category Filter

            VStack(alignment: .leading, spacing: 10) {

                Text("Filter by category")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)

                Menu {

                    Button("All Categories") {
                        selectedCategory = "All"
                    }

                    ForEach(InvoiceCategory.allCases) { category in

                        Button(category.rawValue) {
                            selectedCategory = category.rawValue
                        }
                    }

                } label: {

                    HStack {

                        Image(systemName: "slider.horizontal.3")
                            .foregroundColor(purple)

                        Text(selectedCategory == "All"
                             ? "All Categories"
                             : selectedCategory)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)

                        Spacer()

                        Image(systemName: "chevron.down")
                            .font(.caption)
                            .foregroundColor(purple)
                    }
                    .padding(15)
                    .background(Color.white)
                    .cornerRadius(15)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(lightPurple, lineWidth: 1)
                    )
                }
            }
            .padding(.horizontal, 20)

            // Invoice Cards

            if filteredInvoices.isEmpty {

                Spacer()

                VStack(spacing: 15) {

                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(purple)

                    Text("No Invoices Found")
                        .font(.title3)
                        .fontWeight(.bold)

                    Text(searchText.isEmpty
                         ? "Add your first invoice to get started."
                         : "Try another search or category.")

                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(30)
                .background(Color.white)
                .cornerRadius(22)
                .padding(.horizontal, 20)

                Spacer()

            } else {

                ScrollView(showsIndicators: false) {

                    LazyVStack(spacing: 14) {

                        ForEach(filteredInvoices) { invoice in

                            NavigationLink {

                                InvoiceDetailView(
                                    invoice: invoice,
                                    viewModel: viewModel
                                )

                            } label: {

                                invoiceRow(invoice)
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .trailing) {

                                Button(role: .destructive) {

                                    deleteInvoice(invoice)

                                } label: {

                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 5)
                    .padding(.bottom, 20)
                }
            }
        }
        .background(backgroundColor)
        .searchable(text: $searchText, prompt: "Search invoices")
        .navigationTitle("Invoice Tracker")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            ToolbarItem(placement: .navigationBarTrailing) {

                NavigationLink {

                    AddInvoiceView(viewModel: viewModel)

                } label: {

                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(purple)
                }
            }
        }
        .tint(purple)
    }

    // Modern Invoice Card

    func invoiceRow(_ invoice: Invoice) -> some View {

        VStack(alignment: .leading, spacing: 14) {

            HStack(spacing: 12) {

                Image(systemName: "doc.text.fill")
                    .font(.title2)
                    .foregroundColor(purple)
                    .frame(width: 48, height: 48)
                    .background(lightPurple)
                    .cornerRadius(15)

                VStack(alignment: .leading, spacing: 5) {

                    Text(invoice.invoiceTitle)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)

                    Text(invoice.clientName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
            }

            Divider()

            HStack {

                VStack(alignment: .leading, spacing: 5) {

                    Text("AMOUNT")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)

                    Text(String(format: "₹%.2f", invoice.amount))
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(purple)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 7) {

                    Text(invoice.currentStatus.rawValue)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(statusColor(invoice))
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(statusColor(invoice).opacity(0.12))
                        .cornerRadius(10)

                    Text(invoice.category.rawValue)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            HStack(spacing: 6) {

                Image(systemName: "calendar")
                    .foregroundColor(purple)

                Text("Due: \(invoice.dueDate.formatted(date: .abbreviated, time: .omitted))")
                    .foregroundColor(.secondary)

                Spacer()
            }
            .font(.caption)
        }
        .padding(17)
        .background(Color.white)
        .cornerRadius(21)
        .shadow(color: purple.opacity(0.07), radius: 9, x: 0, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 21)
                .stroke(lightPurple, lineWidth: 1)
        )
    }

    // Delete Invoice

    func deleteInvoice(_ invoice: Invoice) {

        if let index = viewModel.invoices.firstIndex(
            where: { $0.id == invoice.id }
        ) {

            viewModel.deleteInvoice(at: IndexSet(integer: index))
        }
    }

    // Status Colors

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

