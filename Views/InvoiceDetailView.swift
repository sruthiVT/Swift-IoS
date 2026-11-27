import SwiftUI

struct InvoiceDetailView: View {

    let invoice: Invoice
    @ObservedObject var viewModel: InvoiceViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteAlert = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                Text(invoice.invoiceTitle)
                    .font(.largeTitle)
                    .bold()

                detailRow("Client Name", invoice.clientName)

                detailRow("Category", invoice.category.rawValue)

                detailRow(
                    "Issue Date",
                    invoice.issueDate.formatted(date: .long, time: .omitted)
                )

                detailRow(
                    "Due Date",
                    invoice.dueDate.formatted(date: .long, time: .omitted)
                )

                detailRow(
                    "Invoice Amount",
                    String(format: "₹%.2f", invoice.amount)
                )

                detailRow("Payment Status", invoice.currentStatus.rawValue)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Additional Notes")
                        .font(.headline)

                    Text(invoice.notes.isEmpty ? "No notes added" : invoice.notes)
                        .foregroundColor(.secondary)
                }

                // Edit button
                NavigationLink {
                    EditInvoiceView(
                        invoice: invoice,
                        viewModel: viewModel
                    )
                } label: {
                    Label("Edit Invoice", systemImage: "pencil")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                // Delete button
                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Label("Delete Invoice", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .alert("Delete Invoice?", isPresented: $showDeleteAlert) {
                    Button("Cancel", role: .cancel) { }

                    Button("Delete", role: .destructive) {
                        if let index = viewModel.invoices.firstIndex(
                            where: { $0.id == invoice.id }
                        ) {
                            viewModel.deleteInvoice(
                                at: IndexSet(integer: index)
                            )
                        }

                        dismiss()
                    }
                } message: {
                    Text("Are you sure you want to delete this invoice?")
                }
            }
            .padding()
        }
        .navigationTitle("Invoice Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    // Reusable detail row
    func detailRow(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.headline)

            Text(value)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}
