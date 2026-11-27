import Foundation
import Combine

class InvoiceViewModel: ObservableObject {

    @Published var invoices: [Invoice] = [] {
        didSet {
            invoiceService.saveInvoices(invoices)
        }
    }

    private let invoiceService = InvoiceService()

    // Load saved invoices
    init() {
        invoices = invoiceService.loadInvoices()
    }

    // Add invoice
    func addInvoice(_ invoice: Invoice) {
        invoices.append(invoice)
    }

    // Delete invoice
    func deleteInvoice(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            invoices.remove(at: index)
        }
    }

    // Update invoice
    func updateInvoice(_ updatedInvoice: Invoice) {
        if let index = invoices.firstIndex(where: {
            $0.id == updatedInvoice.id
        }) {
            invoices[index] = updatedInvoice
        }
    }

    // Search invoices
    func searchInvoices(_ searchText: String) -> [Invoice] {
        if searchText.isEmpty {
            return invoices
        }

        return invoices.filter {
            $0.invoiceTitle.localizedCaseInsensitiveContains(searchText) ||
            $0.clientName.localizedCaseInsensitiveContains(searchText)
        }
    }

    // Filter by category
    func filterInvoices(by category: InvoiceCategory) -> [Invoice] {
        return invoices.filter {
            $0.category == category
        }
    }
}
