import SwiftUI

struct ContentView: View {

    var body: some View {

        VStack {

            let name: String = "Sruthi"
            let age: Int = 21
            let mark: Double = 89.5
            let isPassed: Bool = true

            Text("STUDENT DETAILS")
                .font(.title)

            Text("Name:")
            Text(name)

            Text("Age: " + String(age))

        .padding()
    }
  }
}