import SwiftUI

struct ContentView: View {

    var body: some View {

        VStack(spacing: 12) {

            let a = 10
            let b = 10

            Text("CALCULATOR")
                .font(.title)
                .bold()

            Text("Addition: " + String(a + b))
            Text("Subtraction: " + String(a - b))
            Text("Multiplication: " + String(a * b))
            Text("Division: " + String(a / b))
            Text("Remainder: " + String(a % b))
        }
        .padding()
    }
}
