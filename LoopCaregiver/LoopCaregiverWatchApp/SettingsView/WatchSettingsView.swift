//
//  WatchSettingsView.swift
//  LoopCaregiverWatchApp
//
//  Created by Bill Gestrich on 12/26/23.
//

import LoopCaregiverKit
import SwiftUI
import WidgetKit

struct WatchSettingsView: View {
    @ObservedObject var connectivityManager: WatchService
    @ObservedObject var accountService: AccountServiceManager
    @ObservedObject var settings: CaregiverSettings
    @StateObject private var settingsViewModel = SettingsViewModel()
    @State private var selectedLooper: Looper?
    
    @AppStorage("lastPhoneDebugMessage", store: UserDefaults(suiteName: Bundle.main.appGroupSuiteName))
    var lastPhoneDebugMessage: String = ""
    @State private var glucosePreference: GlucoseUnitPrefererence = .milligramsPerDeciliter
    
    var body: some View {
        VStack {
            Form {
                Picker("Лупер", selection: $selectedLooper) {
                    ForEach(accountService.loopers) { looper in
                        Text(looper.name).tag(looper as Looper?)
                    }
                }
                Picker("Глюкоза", selection: $glucosePreference, content: {
                    ForEach(GlucoseUnitPrefererence.allCases, id: \.self, content: { item in
                        Text(item.presentableDescription).tag(item)
                    })
                })
                Toggle("Показывать предсказания", isOn: $settings.timelinePredictionEnabled)
                Section("Подключение телефона") {
                    LabeledContent("Сессия поддерживается", value: connectivityManager.sessionsSupported() ? "ДА" : "НЕТ")
                    LabeledContent("Сессия активна", value: connectivityManager.activated ? "ДА" : "НЕТ")
                    LabeledContent("Приложение установлено", value: connectivityManager.isCounterpartAppInstalled() ? "ДА" : "НЕТ")
                    LabeledContent("Телефон доступен", value: connectivityManager.isReachable() ? "ДА" : "НЕТ")
                    LabeledContent("Сеть", value: settingsViewModel.networkAvailable ? "ДА" : "НЕТ")
                }
                Section("Виджеты") {
                    Button(action: {
                        WidgetCenter.shared.invalidateConfigurationRecommendations()
                    }, label: {
                        Text("Старые рекомендации")
                    })
                    Button(action: {
                        WidgetCenter.shared.reloadAllTimelines()
                    }, label: {
                        Text("Обновить график")
                    })
                }
            }
        }
        .navigationTitle("Настройки")
        .onAppear {
            self.glucosePreference = settings.glucosePreference
        }
        .onChange(of: glucosePreference, {
            if settings.glucosePreference != glucosePreference {
                settings.glucosePreference = glucosePreference
                reloadWidget()
            }
        })
        // selectedLooper Bindings
        .onAppear {
            self.selectedLooper = accountService.selectedLooper
        }
        .onChange(of: selectedLooper) { _, newValue in
            if let newValue, accountService.selectedLooper != newValue {
                do {
                    try accountService.updateActiveLoopUser(newValue)
                } catch {
                    print("Ошибка при обновлении данных лупера: \(error)")
                }
            }
        }
        .onChange(of: accountService.selectedLooper) { _, newValue in
            if self.selectedLooper != newValue {
                self.selectedLooper = newValue
            }
        }
    }
    
    func reloadWidget() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}
