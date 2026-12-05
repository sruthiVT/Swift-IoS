import SwiftUI

struct InvoiceDetailView: View {

    let invoice: Invoice

    @ObservedObject var viewModel: InvoiceViewModel

    @Environment(\.dismiss) private var dismiss

    @State private var showDeleteAlert = false

    private let purple = Color(red: 0.40, green: 0.24, blue: 0.75)
    private let lightPurple = Color(red: 0.95, green: 0.92, blue: 1.0)
    private let backgroundColor = Color(red: 0.98, green: 0.97, blue: 1.0)

    var body: some View {

        ScrollView(showsIndicators: false) {

            VStack(alignment: .leading, spacing: 22) {

                // Invoice Header

                HStack(spacing: 15) {

                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 30))
                        .foregroundColor(purple)
                        .frame(width: 65, height: 65)
                        .background(lightPurple)
                        .cornerRadius(20)

                    VStack(alignment: .leading, spacing: 6) {

                        Text("INVOICE DETAILS")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(1.3)
                            .foregroundColor(purple)

                        Text(invoice.invoiceTitle)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .lineLimit(2)

                        Text("Manage your invoice information")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()
                }
                .padding(.top, 12)

                // Amount Card

                VStack(alignment: .leading, spacing: 18) {

                    HStack {

                        Label("TOTAL AMOUNT", systemImage: "wallet.pass.fill")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(1)
                            .foregroundColor(.white.opacity(0.85))

                        Spacer()

                        Image(systemName: "arrow.up.right")
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Text(String(format: "₹%.2f", invoice.amount))
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)

                    Text("Invoice value")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(23)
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
                .shadow(color: purple.opacity(0.22), radius: 12, x: 0, y: 6)

                // Payment Status

                VStack(alignment: .leading, spacing: 15) {

                    Text("Payment Overview")
                        .font(.headline)
                        .foregroundColor(.primary)

                    HStack(spacing: 13) {

                        Image(systemName: statusIcon)
                            .font(.title2)
                            .foregroundColor(statusColor)
                            .frame(width: 48, height: 48)
                            .background(statusColor.opacity(0.12))
                            .cornerRadius(15)

                        VStack(alignment: .leading, spacing: 5) {

                            Text("Current Status")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            Text(invoice.currentStatus.rawValue)
                                .font(.headline)
                                .foregroundColor(statusColor)
                        }

                        Spacer()

                        Image(systemName: "checkmark.seal.fill")
                            .font(.title2)
                            .foregroundColor(statusColor.opacity(0.7))
                    }
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(21)
                .shadow(color: purple.opacity(0.05), radius: 7, x: 0, y: 3)

                // Client Information

                VStack(alignment: .leading, spacing: 17) {

                    Label("Client Information", systemImage: "person.crop.circle.fill")
                        .font(.headline)
                        .foregroundColor(purple)

                    detailRow(
                        "Client Name",
                        invoice.clientName,
                        "person.fill"
                    )

                    Divider()

                    detailRow(
                        "Category",
                        invoice.category.rawValue,
                        "folder.fill"
                    )
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(21)

                // Date Information

                VStack(alignment: .leading, spacing: 17) {

                    Label("Date Information", systemImage: "calendar")
                        .font(.headline)
                        .foregroundColor(purple)

                    detailRow(
                        "Issue Date",
                        invoice.issueDate.formatted(date: .long, time: .omitted),
                        "calendar"
                    )

                    Divider()

                    detailRow(
                        "Due Date",
                        invoice.dueDate.formatted(date: .long, time: .omitted),
                        "calendar.badge.clock"
                    )
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(21)

                // Notes

                VStack(alignment: .leading, spacing: 12) {

                    Label("Additional Notes", systemImage: "note.text")
                        .font(.headline)
                        .foregroundColor(purple)

                    Text(invoice.notes.isEmpty ? "No notes added" : invoice.notes)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(21)

                // Edit Button

                NavigationLink {

                    EditInvoiceView(
                        invoice: invoice,
                        viewModel: viewModel
                    )

                } label: {

                    HStack {

                        Image(systemName: "pencil")
                        Text("Edit Invoice")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(17)
                    .background(
                        LinearGradient(
                            colors: [purple, Color(red: 0.58, green: 0.38, blue: 0.88)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(17)
                }

                // Delete Button

                Button(role: .destructive) {

                    showDeleteAlert = true

                } label: {

                    HStack {

                        Image(systemName: "trash")
                        Text("Delete Invoice")
                    }
                    .font(.headline)
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding(17)
                    .background(Color.red.opacity(0.08))
                    .cornerRadius(17)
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
            .padding(20)
        }
        .background(backgroundColor)
        .navigationTitle("Invoice Details")
        .navigationBarTitleDisplayMode(.inline)
        .tint(purple)
    }

    // Information Row

    func detailRow(
        _ title: String,
        _ value: String,
        _ symbol: String
    ) -> some View {

        HStack(spacing: 13) {

            Image(systemName: symbol)
                .font(.headline)
                .foregroundColor(purple)
                .frame(width: 42, height: 42)
                .background(lightPurple)
                .cornerRadius(13)

            VStack(alignment: .leading, spacing: 5) {

                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(value)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }

            Spacer()
        }
    }

    // Status Color

    var statusColor: Color {

        if invoice.currentStatus == .paid {
            return .green
        } else if invoice.currentStatus == .overdue {
            return .red
        } else {
            return .orange
        }
    }

    // Status Icon

    var statusIcon: String {

        if invoice.currentStatus == .paid {
            return "checkmark.circle.fill"
        } else if invoice.currentStatus == .overdue {
            return "exclamationmark.circle.fill"
        } else {
            return "clock.fill"
        }
    }
}
