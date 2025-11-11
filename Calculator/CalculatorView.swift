//
//  CalculatorView.swift
//  Calculator
//
//  Created by Krunal on 11/11/25.
//

import SwiftUI

struct CalculatorView: View {
    @State private var display = "0"
    @State private var currentValue: Double = 0
    @State private var previousValue: Double = 0
    @State private var operation: Operation? = nil
    @State private var shouldResetDisplay = false
    
    enum Operation {
        case add, subtract, multiply, divide
    }
    
    let buttons: [[CalculatorButton]] = [
        [.clear, .negative, .percent, .divide],
        [.seven, .eight, .nine, .multiply],
        [.four, .five, .six, .subtract],
        [.one, .two, .three, .add],
        [.zero, .decimal, .equals]
    ]
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 12) {
                Spacer()
                
                // Display
                HStack {
                    Spacer()
                    Text(display)
                        .font(.system(size: 80, weight: .light))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(.horizontal)
                }
                .padding(.bottom, 20)
                
                // Buttons
                ForEach(buttons, id: \.self) { row in
                    HStack(spacing: 12) {
                        ForEach(row, id: \.self) { button in
                            CalculatorButtonView(button: button) {
                                handleButtonTap(button)
                            }
                        }
                    }
                }
                .padding(.bottom)
            }
            .padding()
        }
    }
    
    func handleButtonTap(_ button: CalculatorButton) {
        switch button {
        case .clear:
            display = "0"
            currentValue = 0
            previousValue = 0
            operation = nil
            
        case .negative:
            if let value = Double(display) {
                currentValue = -value
                display = formatNumber(currentValue)
            }
            
        case .percent:
            if let value = Double(display) {
                currentValue = value / 100
                display = formatNumber(currentValue)
            }
            
        case .decimal:
            if shouldResetDisplay {
                display = "0."
                shouldResetDisplay = false
            } else if !display.contains(".") {
                display += "."
            }
            
        case .equals:
            performOperation()
            operation = nil
            shouldResetDisplay = true
            
        case .add, .subtract, .multiply, .divide:
            if operation != nil {
                performOperation()
            } else {
                previousValue = Double(display) ?? 0
            }
            operation = button.operation
            shouldResetDisplay = true
            
        default:
            if shouldResetDisplay {
                display = button.rawValue
                shouldResetDisplay = false
            } else {
                if display == "0" {
                    display = button.rawValue
                } else {
                    display += button.rawValue
                }
            }
        }
    }
    
    func performOperation() {
        guard let operation = operation else { return }
        currentValue = Double(display) ?? 0
        
        switch operation {
        case .add:
            currentValue = previousValue + currentValue
        case .subtract:
            currentValue = previousValue - currentValue
        case .multiply:
            currentValue = previousValue * currentValue
        case .divide:
            if currentValue != 0 {
                currentValue = previousValue / currentValue
            }
        }
        
        display = formatNumber(currentValue)
        previousValue = currentValue
    }
    
    func formatNumber(_ number: Double) -> String {
        if number.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", number)
        } else {
            return String(number)
        }
    }
}

struct CalculatorButtonView: View {
    let button: CalculatorButton
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(button.rawValue)
                .font(.system(size: 32, weight: .medium))
                .foregroundColor(button.textColor)
                .frame(width: buttonWidth, height: buttonHeight)
                .background(button.backgroundColor)
                .cornerRadius(buttonWidth / 2)
        }
    }
    
    var buttonWidth: CGFloat {
        button == .zero ? 168 : 80
    }
    
    var buttonHeight: CGFloat {
        80
    }
}

enum CalculatorButton: String, Hashable {
    case zero = "0", one = "1", two = "2", three = "3", four = "4"
    case five = "5", six = "6", seven = "7", eight = "8", nine = "9"
    case add = "+", subtract = "−", multiply = "×", divide = "÷"
    case equals = "=", clear = "AC", negative = "+/−", percent = "%"
    case decimal = "."
    
    var backgroundColor: Color {
        switch self {
        case .add, .subtract, .multiply, .divide, .equals:
            return Color.orange
        case .clear, .negative, .percent:
            return Color(.lightGray)
        default:
            return Color(.darkGray)
        }
    }
    
    var textColor: Color {
        switch self {
        case .clear, .negative, .percent:
            return .black
        default:
            return .white
        }
    }
    
    var operation: CalculatorView.Operation? {
        switch self {
        case .add: return .add
        case .subtract: return .subtract
        case .multiply: return .multiply
        case .divide: return .divide
        default: return nil
        }
    }
}

//struct CalculatorView: View {
//    var body: some View {
//        CalculatorView()
//    }
//}

#Preview {
    CalculatorView()
}
