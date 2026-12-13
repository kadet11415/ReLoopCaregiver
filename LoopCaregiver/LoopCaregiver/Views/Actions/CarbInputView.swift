//
//  CarbInputView.swift
//  LoopCaregiver
//
//  Created by Bill Gestrich on 11/13/22.
//

import LocalAuthentication
import LoopCaregiverKit
import LoopKitUI
import SwiftUI

struct CarbInputView: View {
    var looperService: LooperService
    @ObservedObject var settings: CaregiverSettings
    @Binding var showSheetView: Bool
    
    @State private var carbInput: String = ""
    @State private var foodType: String = "" // TODO: Pass This back to Loop for descriptive entries
    @State private var absorption: String = "3" // TODO: Get Looper's default medium absorption
    @State private var submissionInProgress = false
    @State private var isPresentingConfirm = false
    @State private var pickerConsumedDate = Date()
    @State private var showDatePickerSheet = false
    @State private var showFoodEmojis = true
    @State private var errorText: String?
    @State private var foodTypeWidth = 180.0
    @FocusState private var carbInputViewIsFocused: Bool
    @FocusState private var absorptionInputFieldIsFocused: Bool
    
    private let minAbsorptionTimeInHours = 0.5
    private let maxAbsorptionTimeInHours = 8.0
    private let maxPastCarbEntryHours = 12
    private let maxFutureCarbEntryHours = 1
    private let unitFrameWidth: CGFloat = 20.0
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    carbEntryForm
                    if let errorText {
                        Text(errorText)
                            .foregroundColor(.critical)
                            .padding()
                    }
                    Text("Углеводы будут сохранены без болюса. Введение углеводов может увеличить количество автоболюсов в соответствии с Вашими настройками Loop.")
                        .padding()
                    Button("Сохранить без болюса") {
                        deliverButtonTapped()
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .disabled(disableForm())
                    .padding()
                    .alert("Вы уверены?", isPresented: $isPresentingConfirm) {
                        Button("Сохранить") {
                            deliverConfirmationButtonTapped()
                        }
                        Button("Отмена", role: .cancel) {}
                    } message: {
                        Text("Сохранить \(carbInput)г углеводов для \(looperService.looper.name)?")
                    }
                }
                .disabled(submissionInProgress)
                if submissionInProgress {
                    ProgressView()
                }
            }
            .navigationBarTitle(Text("Добавить углеводов"), displayMode: .inline)
            .navigationBarItems(leading: Button(action: {
                self.showSheetView = false
            }, label: {
                Text("Отмена")
            })
            )
            .sheet(isPresented: $showDatePickerSheet) {
                VStack {
                    Text("Дата")
                        .font(.headline)
                        .padding()
                    Form {
                        DatePicker("Время", selection: $pickerConsumedDate, displayedComponents: [.hourAndMinute, .date])
                            .datePickerStyle(.automatic)
                    }
                }.presentationDetents([.fraction(1 / 4)])
            }
        }
    }
    
    var carbEntryForm: some View {
        Form {
            LabeledContent {
                HStack {
                    TextField(
                        "0",
                        text: $carbInput
                    )
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .focused($carbInputViewIsFocused)
                    .onAppear(perform: {
                        carbInputViewIsFocused = true
                    })
                    Text("г")
                        .frame(width: unitFrameWidth)
                }
            } label: {
                Text("Потребляемое количество")
            }
            
            LabeledContent {
                HStack {
                    Button {} label: {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(Color.blue)
                            .font(.title)
                            .accessibilityLabel(Text("Subtract Minutes"))
                    }
                    .accessibilityAddTraits(.isButton)
                    .onTapGesture {
                        pickerConsumedDate -= 15 * 60
                    }
                    Button {
                        showDatePickerSheet = true
                    } label: {
                        Text(pickerConsumedDate, format: Date.FormatStyle().hour().minute())
                    }
                    Button {} label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(Color.blue)
                            .font(.title)
                            .accessibilityLabel(Text("Add Minutes"))
                    }
                    .accessibilityAddTraits(.isButton)
                    .onTapGesture {
                        pickerConsumedDate += 15 * 60
                    }
                }
            } label: {
                Text("Время")
            }
            
            // TODO: can we get absorption from Loop directly via .slow, .medium, .fast?
            // Create the "Food Type" row to hold emojis/typed description
            HStack {
                LabeledContent {
                    TextField("", text: $foodType)
                        .accessibilityAddTraits(.isButton)
                        .multilineTextAlignment(.trailing)
                    // Capture the user's tap to override emoji shortcut entries
                    // User can type in their own description (or go back to selecting emoji)
                        .onTapGesture {
                            showFoodEmojis = false
                            foodTypeWidth = .infinity
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)
                } label: {
                    Text("Тип пищи")
                }
                .frame(width: foodTypeWidth, height: 30, alignment: .trailing)
                Spacer()
                
                // Fast carb entry emoji
                if showFoodEmojis {
                    Button(action: {
                    }, label: {
                        Text("🍭")
                    })
                    .accessibilityAddTraits(.isButton)
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .onTapGesture {
                        absorption = LocalizationUtils.presentableStringFromHoursAmount(0.5)
                    }
                    Spacer()
                    
                    // Medium carb entry emoji
                    Button(action: {
                    }, label: {
                        Text("🌮")
                    })
                    .accessibilityAddTraits(.isButton)
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .onTapGesture {
                        absorption = LocalizationUtils.presentableStringFromHoursAmount(3.0)
                    }
                    Spacer()
                    
                    // Slow carb entry emoji
                    Button(action: {},
                           label: {
                        Text("🍕")
                    })
                    .accessibilityAddTraits(.isButton)
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .onTapGesture {
                        absorption = LocalizationUtils.presentableStringFromHoursAmount(5.0)
                    }
                    Spacer()
                    
                    // Custom carb entry emoji, move focus to the absorption input field
                    Button(action: {
                    }, label: {
                        Text("🍽️")
                    })
                    .accessibilityAddTraits(.isButton)
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .onTapGesture {
                        absorption = ""
                        absorptionInputFieldIsFocused = true
                    }
                }
            }
            
            LabeledContent {
                HStack {
                    TextField(
                        "",
                        text: $absorption
                    )
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .focused($absorptionInputFieldIsFocused)
                    Text("ч")
                        .frame(width: unitFrameWidth)
                }
            } label: {
                Text("Время усвоения")
            }
        }
    }
    
    private func deliverButtonTapped() {
        carbInputViewIsFocused = false
        do {
            errorText = nil
            try validateForm()
            isPresentingConfirm = true
        } catch {
            errorText = error.localizedDescription
        }
    }
    
    @MainActor
    private func deliverConfirmationButtonTapped() {
        Task {
            let message = String(format: NSLocalizedString("Авторизация для сохранения углеводов", bundle: .main, comment: "The message displayed during a device authentication prompt for carb specification"))
            
            guard await authenticationHandler(message) else {
                errorText = "Требуется авторизация"
                return
            }
            
            submissionInProgress = true
            do {
                try await deliverCarbs()
                CaregiverAnalytics.shared.recordCarbEntrySent()
                showSheetView = false
            } catch {
                errorText = error.localizedDescription
            }
            
            submissionInProgress = false
        }
    }
    
    private func deliverCarbs() async throws {
        let fieldValues = try getCarbFieldValues()
        _ = try await looperService.remoteDataSource.deliverCarbs(amountInGrams: fieldValues.amountInGrams,
                                                                  absorptionTime: fieldValues.absorptionTime,
                                                                  consumedDate: fieldValues.consumedDate)
    }
    
    private func validateForm() throws {
        _ = try getCarbFieldValues()
    }
    
    private func maxCarbAmount() -> Int {
        return settings.maxCarbAmount
    }
    
    private func getCarbFieldValues() throws -> CarbInputViewFormValues {
        guard let carbAmountInGrams = LocalizationUtils.doubleFromUserInput(carbInput), carbAmountInGrams > 0 else {
            throw CarbInputViewError.invalidCarbAmount
        }
        
        guard carbAmountInGrams <= Double(maxCarbAmount()) else {
            throw CarbInputViewError.exceedsMaxAllowed(maxAllowed: maxCarbAmount())
        }
        
        guard let absorptionInHours = LocalizationUtils.doubleFromUserInput(absorption), absorptionInHours >= minAbsorptionTimeInHours, absorptionInHours <= maxAbsorptionTimeInHours else {
            throw CarbInputViewError.invalidAbsorptionTime(minAbsorptionTimeInHours: minAbsorptionTimeInHours, maxAbsorptionTimeInHours: maxAbsorptionTimeInHours)
        }
        
        let now = Date()
        // We "randomize" the milliseconds to avoid issue with NS which
        // doesn't allow entries at the same second.
        let consumedDate = pickerConsumedDate.dateUsingCurrentSeconds()
        
        let oldestAcceptedDate = now.addingTimeInterval(-60 * 60 * Double(maxPastCarbEntryHours))
        let latestAcceptedDate = now.addingTimeInterval(60 * 60 * Double(maxFutureCarbEntryHours))
        
        guard consumedDate >= oldestAcceptedDate else {
            throw CarbInputViewError.exceedsMaxPastHours(maxPastHours: maxPastCarbEntryHours)
        }
        
        guard consumedDate <= latestAcceptedDate else {
            throw CarbInputViewError.exceedsMaxFutureHours(maxFutureHours: maxFutureCarbEntryHours)
        }
        
        return CarbInputViewFormValues(amountInGrams: carbAmountInGrams, absorptionInHours: absorptionInHours, consumedDate: consumedDate)
    }
    
    private func disableForm() -> Bool {
        return submissionInProgress || carbInput.isEmpty || absorption.isEmpty
    }
    
    var authenticationHandler: (String) async -> Bool = { message in
        return await withCheckedContinuation { continuation in
            LocalAuthentication.deviceOwnerCheck(message) { result in
                switch result {
                case .success:
                    continuation.resume(returning: true)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }
    
    private var dateFormatter: DateFormatter {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .short
        return dateFormatter
    }
}

struct CarbInputViewFormValues {
    let amountInGrams: Double
    let absorptionInHours: Double
    let consumedDate: Date
    
    var absorptionTime: TimeInterval {
        return absorptionInHours * 60 * 60
    }
}

enum CarbInputViewError: LocalizedError {
    case invalidCarbAmount
    case exceedsMaxAllowed(maxAllowed: Int)
    case invalidAbsorptionTime(minAbsorptionTimeInHours: Double, maxAbsorptionTimeInHours: Double)
    case exceedsMaxPastHours(maxPastHours: Int)
    case exceedsMaxFutureHours(maxFutureHours: Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidCarbAmount:
            return "Введите необходимое количество углеводов в граммах."
        case let .exceedsMaxAllowed(maxAllowed):
            return "Введите углеводы до \(maxAllowed) г. Максимум может быть изменен в настройках Caregiver."
        case let .invalidAbsorptionTime(minAbsorptionTimeInHours, maxAbsorptionTimeInHours):
            let presentableMinAbsorptionInHours = LocalizationUtils.presentableStringFromHoursAmount(minAbsorptionTimeInHours)
            let presentableMaxAbsorptionInHours = LocalizationUtils.presentableStringFromHoursAmount(maxAbsorptionTimeInHours)
            return "Введите время усвоения между \(presentableMinAbsorptionInHours) и \(presentableMaxAbsorptionInHours) часов"
        case let .exceedsMaxPastHours(maxPastHours):
            return "Время должно быть в пределах предыдущего \(maxPastHours) \(pluralizeHour(count: maxPastHours))"
        case let .exceedsMaxFutureHours(maxFutureHours):
            return "Время должно быть в пределах следующего \(maxFutureHours) \(pluralizeHour(count: maxFutureHours))"
        }
    }
    
    func pluralizeHour(count: Int) -> String {
        return count > 1 ? "часов" : "час"
    }
}

#Preview {
    let composer = ServiceComposerPreviews()
    let looper = composer.accountServiceManager.selectedLooper!
    var showSheetView = true
    let showSheetBinding = Binding<Bool>(get: { showSheetView }, set: { showSheetView = $0 })
    let looperService = composer.accountServiceManager.createLooperService(looper: looper)
    return CarbInputView(looperService: looperService, settings: composer.settings, showSheetView: showSheetBinding)
}

extension Date {
    func dateUsingCurrentSeconds() -> Date {
        let calendar = Calendar.current
        
        // Extracting components from the original date
        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: self)
        
        // Getting the current seconds and milliseconds
        let now = Date()
        let nowSeconds = calendar.component(.second, from: now)
        let nowMillisecond = calendar.component(.nanosecond, from: now) / 1_000_000
        
        // Setting the seconds and millisecond components
        components.second = nowSeconds
        components.nanosecond = nowMillisecond * 1_000_000
        
        // Creating a new date with these components
        return calendar.date(from: components) ?? self
    }
}
