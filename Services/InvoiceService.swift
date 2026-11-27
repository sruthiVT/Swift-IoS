import Foundation

class InvoiceService {

    private let storageKey = "savedInvoices"

    // Save invoices
    func saveInvoices(_ invoices: [Invoice]) {
        do {
            let data = try JSONEncoder().encode(invoices)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("Error saving invoices: \(error.localizedDescription)")
        }
    }

    // Load invoices
    func loadInvoices() -> [Invoice] {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return []
        }

        do {
            return try JSONDecoder().decode([Invoice].self, from: data)
        } catch {
            print("Error loading invoices: \(error.localizedDescription)")
            return []
        }
    }
}
