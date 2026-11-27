import SwiftUI

struct AddInvoiceView: View {

    @ObservedObject var viewModel: InvoiceViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var invoiceTitle = ""
    @State private var clientName = ""
    @State private var category: InvoiceCategory = .webDevelopment
    @State private var issueDate = Date()
    @State private var dueDate = Date()
    @State private var amount = ""
    @State private var notes = ""
    @State private var status: PaymentStatus = .pending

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
                Button("Save Invoice") {
                    saveInvoice()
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
        .navigationTitle("Add Invoice")
        .navigationBarTitleDisplayMode(.inline)
    }

    // Save invoice details
    func saveInvoice() {
        guard let invoiceAmount = Double(amount),
              invoiceAmount > 0 else {
            return
        }

        let newInvoice = Invoice(
            invoiceTitle: invoiceTitle,
            clientName: clientName,
            category: category,
            issueDate: issueDate,
            dueDate: dueDate,
            amount: invoiceAmount,
            notes: notes,
            status: status
        )

        viewModel.addInvoice(newInvoice)
        dismiss()
    }
}
