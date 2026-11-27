import SwiftUI

struct InvoiceListView: View {

    @ObservedObject var viewModel: InvoiceViewModel

    @State private var searchText = ""
    @State private var selectedCategory = "All"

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
        VStack {
            // Category filter
            Picker("Category", selection: $selectedCategory) {
                Text("All").tag("All")

                ForEach(InvoiceCategory.allCases) { category in
                    Text(category.rawValue).tag(category.rawValue)
                }
            }
            .pickerStyle(.menu)
            .padding(.horizontal)

            // Invoice list
            List {
                ForEach(filteredInvoices) { invoice in
                    NavigationLink {
                        InvoiceDetailView(
                            invoice: invoice,
                            viewModel: viewModel
                        )
                    } label: {
                        invoiceRow(invoice)
                    }
                }
                .onDelete { offsets in
                    let invoicesToDelete = offsets.map {
                        filteredInvoices[$0]
                    }

                    for invoice in invoicesToDelete {
                        if let index = viewModel.invoices.firstIndex(
                            where: { $0.id == invoice.id }
                        ) {
                            viewModel.deleteInvoice(
                                at: IndexSet(integer: index)
                            )
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search invoices")
        }
        .navigationTitle("My Invoices")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink {
                    AddInvoiceView(viewModel: viewModel)
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }

    // Invoice row design
    func invoiceRow(_ invoice: Invoice) -> some View {
        VStack(alignment: .leading, spacing: 8) {

            Text(invoice.invoiceTitle)
                .font(.headline)

            Text(invoice.clientName)
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack {
                Text(invoice.category.rawValue)
                    .font(.caption)

                Spacer()

                Text(String(format: "₹%.2f", invoice.amount))
                    .fontWeight(.semibold)
            }

            HStack {
                Text("Due: \(invoice.dueDate.formatted(date: .abbreviated, time: .omitted))")

                Spacer()

                Text(invoice.currentStatus.rawValue)
                    .font(.caption)
                    .foregroundColor(
                        invoice.status == .paid ? .green :
                        invoice.status == .overdue ? .red : .orange
                    )
            }
        }
        .padding(.vertical, 5)
    }
}
