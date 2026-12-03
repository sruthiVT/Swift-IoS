import SwiftUI

struct ContentView: View {

    var body: some View {

        VStack(spacing: 12) {

            let age: Int = 21
            let mark: Double = 85.5
            let name: String = "Sruthi"
            let isPassed: Bool = true

            Text("STUDENT DETAILS")
                .font(.title)
                .bold()

            HStack {
                Text("Name:")
                Text(name)
            }

            HStack {
                Text("Age:")
                Text(String(age))
            }

            HStack {
                Text("Mark:")
                Text(mark, format: .number.precision(.fractionLength(1)))
            }

            HStack {
                Text("Passed:")
                Text(isPassed ? "Yes" : "No")
            }
        }
        .padding()
    }
}
