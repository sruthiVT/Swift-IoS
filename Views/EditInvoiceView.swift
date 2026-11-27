import SwiftUI

struct EditInvoiceView: View {

    let invoice: Invoice
    @ObservedObject var viewModel: InvoiceViewModel

    @Environment(\.dismiss) private var dismiss

    @State private var invoiceTitle: String
    @State private var clientName: String
    @State private var category: InvoiceCategory
    @State private var issueDate: Date
    @State private var dueDate: Date
    @State private var amount: String
    @State private var notes: String
    @State private var status: PaymentStatus

    init(invoice: Invoice, viewModel: InvoiceViewModel) {
        self.invoice = invoice
        self.viewModel = viewModel

        _invoiceTitle = State(initialValue: invoice.invoiceTitle)
        _clientName = State(initialValue: invoice.clientName)
        _category = State(initialValue: invoice.category)
        _issueDate = State(initialValue: invoice.issueDate)
        _dueDate = State(initialValue: invoice.dueDate)
        _amount = State(initialValue: String(invoice.amount))
        _notes = State(initialValue: invoice.notes)
        _status = State(initialValue: invoice.status)
    }

    var body: some View {
        Form {

            Section("Invoice Details") {
                TextField("Invoice Title", text: $invoiceTitle)
                TextField("Client Name", text: $clientName)

                Picker("Category", selection: $category) {
                    ForEach(InvoiceCategory.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
            }

            Section("Dates") {
                DatePicker(
                    "Issue Date",
                    selection: $issueDate,
                    displayedComponents: .date
                )

                DatePicker(
                    "Due Date",
                    selection: $dueDate,
                    in: issueDate...,
                    displayedComponents: .date
                )
            }

            Section("Payment Information") {
                TextField("Amount (₹)", text: $amount)
                    .keyboardType(.decimalPad)

                Picker("Payment Status", selection: $status) {
                    ForEach(PaymentStatus.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
            }

            Section("Additional Notes") {
                TextEditor(text: $notes)
                    .frame(height: 100)
            }

            Section {
                Button("Update Invoice") {
                    updateInvoice()
                }
                .frame(maxWidth: .infinity)
                .disabled(
                    invoiceTitle.trimmingCharacters(in: .whitespaces).isEmpty ||
                    clientName.trimmingCharacters(in: .whitespaces).isEmpty ||
                    Double(amount) == nil ||
                    (Double(amount) ?? 0) <= 0
                )
            }
        }
        .navigationTitle("Edit Invoice")
        .navigationBarTitleDisplayMode(.inline)
    }

    // Update invoice details
    func updateInvoice() {
        guard let invoiceAmount = Double(amount),
              invoiceAmount > 0 else {
            return
        }

        let updatedInvoice = Invoice(
            id: invoice.id,
            invoiceTitle: invoiceTitle,
            clientName: clientName,
            category: category,
            issueDate: issueDate,
            dueDate: dueDate,
            amount: invoiceAmount,
            notes: notes,
            status: status
        )

        viewModel.updateInvoice(updatedInvoice)
        dismiss()
    }
}
