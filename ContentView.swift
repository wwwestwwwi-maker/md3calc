import SwiftUI

enum KeyKind { case digit, op, clear, equals }

struct M3KeyStyle: ButtonStyle {
    let kind: KeyKind

    private var bg: Color {
        switch kind {
        case .digit: return M3.surfaceContainerHigh
        case .op: return M3.secondaryContainer
        case .clear: return M3.tertiaryContainer
        case .equals: return M3.primary
        }
    }

    private var fg: Color {
        switch kind {
        case .digit: return M3.onSurface
        case .op: return M3.onSecondaryContainer
        case .clear: return M3.onTertiaryContainer
        case .equals: return M3.onPrimary
        }
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, minHeight: 74)
            .foregroundColor(fg)
            .background(
                RoundedRectangle(cornerRadius: configuration.isPressed ? 20 : 37, style: .continuous)
                    .fill(bg)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct ContentView: View {
    @StateObject private var vm = CalculatorViewModel()
    @State private var showHistory = false

    var body: some View {
        ZStack {
            M3.surface.ignoresSafeArea()
            VStack(spacing: 0) {
                topBar
                display
                keypad
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .tint(M3.primary)
        .sheet(isPresented: $showHistory) {
            HistorySheet(vm: vm)
                .presentationDetents([.medium, .large])
        }
    }

    private var topBar: some View {
        HStack {
            Spacer()
            Button {
                showHistory = true
            } label: {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(M3.onSurfaceVariant)
                    .frame(width: 48, height: 48)
            }
        }
        .padding(.top, 4)
    }

    private var display: some View {
        VStack(alignment: .trailing, spacing: 8) {
            Spacer(minLength: 0)
            Text(vm.secondaryText)
                .font(.system(size: 24, weight: .regular, design: .rounded))
                .foregroundColor(vm.errorText != nil ? M3.error : M3.onSurfaceVariant)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(height: 30)
            Text(vm.primaryText)
                .font(.system(size: 72, weight: .regular, design: .rounded))
                .foregroundColor(M3.onSurface)
                .lineLimit(1)
                .minimumScaleFactor(0.3)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
        .padding(.horizontal, 12)
        .padding(.bottom, 20)
    }

    private var keypad: some View {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            GridRow {
                key("AC", kind: .clear) { vm.clear() }
                key("( )", kind: .op) { vm.parenthesis() }
                key("%", kind: .op) { vm.percent() }
                key("÷", kind: .op) { vm.op("÷") }
            }
            GridRow {
                key("7", kind: .digit) { vm.digit("7") }
                key("8", kind: .digit) { vm.digit("8") }
                key("9", kind: .digit) { vm.digit("9") }
                key("×", kind: .op) { vm.op("×") }
            }
            GridRow {
                key("4", kind: .digit) { vm.digit("4") }
                key("5", kind: .digit) { vm.digit("5") }
                key("6", kind: .digit) { vm.digit("6") }
                key("−", kind: .op) { vm.op("−") }
            }
            GridRow {
                key("1", kind: .digit) { vm.digit("1") }
                key("2", kind: .digit) { vm.digit("2") }
                key("3", kind: .digit) { vm.digit("3") }
                key("+", kind: .op) { vm.op("+") }
            }
            GridRow {
                key("0", kind: .digit) { vm.digit("0") }
                key(".", kind: .digit) { vm.dot() }
                key(icon: "delete.left", kind: .op) { vm.backspace() }
                key("=", kind: .equals) { vm.equals() }
            }
        }
    }

    private func key(_ title: String? = nil, icon: String? = nil, kind: KeyKind,
                     action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            Group {
                if let icon {
                    Image(systemName: icon).font(.system(size: 26, weight: .medium))
                } else if let title {
                    Text(title).font(.system(size: 32, weight: .medium, design: .rounded))
                }
            }
        }
        .buttonStyle(M3KeyStyle(kind: kind))
    }
}

struct HistorySheet: View {
    @ObservedObject var vm: CalculatorViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if vm.history.isEmpty {
                    Text("История пуста")
                        .foregroundColor(M3.onSurfaceVariant)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(vm.history) { item in
                        Button {
                            vm.use(item)
                            dismiss()
                        } label: {
                            VStack(alignment: .trailing, spacing: 4) {
                                Text(item.expression)
                                    .font(.system(size: 18, design: .rounded))
                                    .foregroundColor(M3.onSurfaceVariant)
                                Text(item.result)
                                    .font(.system(size: 32, weight: .medium, design: .rounded))
                                    .foregroundColor(M3.onSurface)
                            }
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                        .listRowBackground(M3.surfaceContainer)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .background(M3.surface.ignoresSafeArea())
            .navigationTitle("История")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Очистить") { vm.clearHistory() }
                        .disabled(vm.history.isEmpty)
                }
            }
        }
    }
}
