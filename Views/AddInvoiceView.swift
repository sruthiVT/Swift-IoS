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
    @State private var showAmountError = false
    @State private var notes = ""
    @State private var status: PaymentStatus = .pending
    
    private let purple = Color(red: 0.40, green: 0.24, blue: 0.75)
    private let lightPurple = Color(red: 0.95, green: 0.92, blue: 1.0)
    private let backgroundColor = Color(red: 0.98, green: 0.97, blue: 1.0)
    
    var body: some View {
        
        ScrollView {
            VStack(spacing: 22) {
                
                // Header
                VStack(alignment: .leading, spacing: 10) {
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("CREATE INVOICE")
                                .font(.caption)
                                .fontWeight(.bold)
                                .tracking(2)
                                .foregroundColor(purple)
                            
                            Text("New Invoice")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                            .padding(18)
                            .background(
                                LinearGradient(
                                    colors: [purple, purple.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    
                    Text("Add your project and payment details below.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(20)
                .background(lightPurple)
                .clipShape(RoundedRectangle(cornerRadius: 22))
                
                // Invoice Details
                sectionCard(title: "Invoice Details", icon: "doc.text") {
                    
                    customTextField(
                        title: "Invoice Title",
                        icon: "text.alignleft",
                        text: $invoiceTitle
                    )
                    
                    customTextField(
                        title: "Client Name",
                        icon: "person",
                        text: $clientName
                    )
                    
                    VStack(alignment: .leading, spacing: 8) {
                        fieldLabel("Category", icon: "square.grid.2x2")
                        
                        Picker("Category", selection: $category) {
                            ForEach(InvoiceCategory.allCases) { item in
                                Text(item.rawValue).tag(item)
                            }
                        }
                        .tint(purple)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(backgroundColor)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                
                // Invoice Dates
                sectionCard(title: "Invoice Dates", icon: "calendar") {
                    
                    DatePicker(
                        selection: $issueDate,
                        displayedComponents: .date
                    ) {
                        fieldLabel("Issue Date", icon: "calendar")
                    }
                    .tint(purple)
                    
                    Divider()
                    
                    DatePicker(
                        selection: $dueDate,
                        in: issueDate...,
                        displayedComponents: .date
                    ) {
                        fieldLabel("Due Date", icon: "calendar.badge.clock")
                    }
                    .tint(purple)
                }
                
                // Payment Information
                sectionCard(title: "Payment Information", icon: "indianrupeesign.circle") {
                    
                    customTextField(
                        title: "Amount (₹)",
                        icon: "indianrupeesign",
                        text: $amount,
                        isAmount: true
                    )
                    
                    if showAmountError {
                        Text("Please enter a valid amount greater than ₹0.")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    
                    
                    VStack(alignment: .leading, spacing: 12) {
                        
                        Toggle(isOn: Binding(
                            get: { status == .paid },
                            set: { status = $0 ? .paid : .pending }
                        )) {
                            VStack(alignment: .leading, spacing: 5) {
                                Label("Payment Received", systemImage: "creditcard.fill")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("Turn on when the client has paid.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .tint(purple)
                        
                        HStack(spacing: 8) {
                            Image(systemName: "clock.arrow.circlepath")
                                .foregroundColor(purple)
                            
                            Text("Pending or Overdue will be calculated automatically.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(14)
                    .background(backgroundColor)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                    
                    // Additional Notes
                    sectionCard(title: "Additional Notes", icon: "note.text") {
                        
                        TextEditor(text: $notes)
                            .frame(height: 110)
                            .scrollContentBackground(.hidden)
                            .padding(8)
                            .background(backgroundColor)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(alignment: .topLeading) {
                                if notes.isEmpty {
                                    Text("Write a short note about this project...")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                        .padding(.horizontal, 13)
                                        .padding(.vertical, 16)
                                        .allowsHitTesting(false)
                                }
                            }
                    }
                    
                    // Save Button
                    Button {
                        saveInvoice()
                    } label: {
                        
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                            
                            Text("Save Invoice")
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            Image(systemName: "arrow.right")
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .padding(18)
                        .background(
                            LinearGradient(
                                colors: [purple, purple.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: purple.opacity(0.25), radius: 8, y: 4)
                    }
                    .disabled(
                        invoiceTitle.trimmingCharacters(in: .whitespaces).isEmpty ||
                        clientName.trimmingCharacters(in: .whitespaces).isEmpty ||
                        Double(amount) == nil ||
                        (Double(amount) ?? 0) <= 0
                    )
                    .opacity(
                        invoiceTitle.trimmingCharacters(in: .whitespaces).isEmpty ||
                        clientName.trimmingCharacters(in: .whitespaces).isEmpty ||
                        Double(amount) == nil ||
                        (Double(amount) ?? 0) <= 0 ? 0.5 : 1
                    )
                }
                .padding()
            }
            .background(backgroundColor.ignoresSafeArea())
            .navigationTitle("Add Invoice")
            .navigationBarTitleDisplayMode(.inline)
            .tint(purple)
        }
        
        // Section Card
        private func sectionCard<Content: View>(
            title: String,
            icon: String,
            @ViewBuilder content: () -> Content
        ) -> some View {
            
            VStack(alignment: .leading, spacing: 18) {
                
                Label(title, systemImage: icon)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(purple)
                
                content()
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: purple.opacity(0.06), radius: 8, y: 3)
        }
        
        // Field Label
        private func fieldLabel(_ title: String, icon: String) -> some View {
            
            Label(title, systemImage: icon)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
        }
        
        // Custom Text Field
        private func customTextField(
            title: String,
            icon: String,
            text: Binding<String>,
            isAmount: Bool = false
        ) -> some View {
            
            VStack(alignment: .leading, spacing: 8) {
                
                fieldLabel(title, icon: icon)
                
                HStack(spacing: 12) {
                    
                    if isAmount {
                        Text("₹")
                            .fontWeight(.bold)
                            .foregroundColor(purple)
                    }
                    
                    TextField(title, text: text)
                        .keyboardType(isAmount ? .decimalPad : .default)
                }
                .padding(14)
                .background(backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        // Save Invoice
        func saveInvoice() {
            
            guard let invoiceAmount = Double(amount),
                  invoiceAmount > 0 else {
                showAmountError = true
                return
            }
            
            showAmountError = false
            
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
