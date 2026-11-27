import Foundation

// MARK: - Payment Status

enum PaymentStatus: String, Codable, CaseIterable, Identifiable {
    case paid = "Paid"
    case pending = "Pending"
    case overdue = "Overdue"

    var id: String {
        rawValue
    }
}

// MARK: - Invoice Category

enum InvoiceCategory: String, Codable, CaseIterable, Identifiable {
    case webDevelopment = "Web Development"
    case design = "Design"
    case consulting = "Consulting"
    case writing = "Writing"

    var id: String {
        rawValue
    }
}

// MARK: - Invoice Model

struct Invoice: Identifiable, Codable {

    var id: UUID = UUID()

    var invoiceTitle: String
    var clientName: String
    var category: InvoiceCategory

    var issueDate: Date
    var dueDate: Date

    var amount: Double
    var notes: String

    var status: PaymentStatus = .pending

    var currentStatus: PaymentStatus {
    if status == .paid {
        return .paid
    }

    if Calendar.current.startOfDay(for: dueDate) <
       Calendar.current.startOfDay(for: Date()) {
        return .overdue
    }

    return .pending
}
}
