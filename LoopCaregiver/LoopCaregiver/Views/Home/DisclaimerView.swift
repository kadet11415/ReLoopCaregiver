//
//  DisclaimerView.swift
//  LoopCaregiver
//
//  Created by Bill Gestrich on 2/12/23.
//

import SwiftUI

struct DisclaimerView: View {
    @ObservedObject var viewModel = DisclaimerViewModel()

    var disclaimerAgreedTo: () -> Void

    var body: some View {
        NavigationStack {
            VStack {
                List(viewModel.lines, id: \.value) { line in
                    Text(line.value)
                        .font(.callout)
                }
                .scrollIndicators(.visible)
                Button("Продолжить, принимая риски") {
                    disclaimerAgreedTo()
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
                .padding()
            }.navigationTitle("Внимание!")
        }
    }
}

struct DisclaimerLine: Identifiable, Equatable {
    let id = UUID()
    let value: String
}

class DisclaimerViewModel: ObservableObject {
    @Published var lines: [DisclaimerLine]

    init() {
        self.lines = [
            DisclaimerLine(value: "Код для удаленного управления, такой как это приложение для сиделок, является в высшей степени экспериментальным и может быть подвержен проблемам, которые могут привести к серьезным рискам для здоровья/жизни человека."),
            DisclaimerLine(value: "Разработчики не заявляют о его безопасности и никому не рекомендуют использовать экспериментальный код. Вы несете полную ответственность за запуск этого кода и делаете это на свой страх и риск."),
            DisclaimerLine(value: "Следует внимательно следить за обновлениями приложений на форумах сообщества Loop, если таковые имеются."),
            DisclaimerLine(value: "Ошибки могут привести к тому, что информация в приложении будет неверной или устаревшей."),
            DisclaimerLine(value: "Это приложение и Nightscout могут отображать не все предоставленные действия (например, из-за сетевых задержек или ошибок). Вы должны знать об этом, чтобы избежать предоставления опасных, дублирующих действий в Loop."),
            DisclaimerLine(value: "QR-код Nightscout и ключ API должны быть защищены. Любой, у кого есть эта информация, может удаленно отправлять команды (болюсы, углеводы и т.д.)."),
            DisclaimerLine(value: "Телефон, на котором установлен Caregiver, должен иметь механизм блокировки. Любой, у кого есть доступ к приложению Caregiver, может удаленно отправлять процедуры (болюсы, углеводы и т.д.). Если телефон потерян или украден, QR-код в настройках Loop следует сбросить."),
            DisclaimerLine(value: "Могут существовать и другие риски, о которых здесь не известно и не упоминается.")
        ]
    }
}
