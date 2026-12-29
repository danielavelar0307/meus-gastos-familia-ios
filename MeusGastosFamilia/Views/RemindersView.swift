import SwiftUI

struct RemindersView: View {
    @ObservedObject var reminders: ReminderManager

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "bell.badge.fill")
                            .font(.title2)
                            .foregroundStyle(BrandTheme.primary)
                            .frame(width: 36, height: 36)
                            .background(BrandTheme.primarySoft)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Lembretes no iPhone")
                                .font(.headline)
                            Text("Mantenha os gastos da família sempre em dia com alertas locais no aparelho.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                if reminders.authorizationStatus == .denied {
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Notificações desativadas nos Ajustes", systemImage: "exclamationmark.triangle.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.orange)
                            Text("Para receber alertas diários ou de fechamento mensal, permita notificações nos Ajustes do iOS.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Button("Abrir Ajustes do iPhone") {
                                reminders.openSystemSettings()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(BrandTheme.primary)
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("Registro diário") {
                    Toggle("Lembrar de lançar gastos todo dia", isOn: $reminders.dailyEnabled)
                        .tint(BrandTheme.primary)
                        .onChange(of: reminders.dailyEnabled) { _ in
                            Task { await reminders.applyDailyReminder() }
                        }

                    if reminders.dailyEnabled {
                        DatePicker(
                            "Horário do lembrete",
                            selection: $reminders.dailyTime,
                            displayedComponents: .hourAndMinute
                        )
                        .onChange(of: reminders.dailyTime) { _ in
                            Task { await reminders.applyDailyReminder() }
                        }
                    }
                }

                Section("Fechamento mensal") {
                    Toggle("Lembrar de revisar o orçamento do mês", isOn: $reminders.monthlyEnabled)
                        .tint(BrandTheme.primary)
                        .onChange(of: reminders.monthlyEnabled) { _ in
                            Task { await reminders.applyMonthlyReminder() }
                        }

                    if reminders.monthlyEnabled {
                        Stepper("Todo dia \(reminders.monthlyDay) às 19:00", value: $reminders.monthlyDay, in: 1...28)
                            .onChange(of: reminders.monthlyDay) { _ in
                                Task { await reminders.applyMonthlyReminder() }
                            }
                    }
                }

                Section {
                    Button {
                        Task { await reminders.sendTestNotification() }
                    } label: {
                        Label("Enviar notificação de teste (5s)", systemImage: "paperplane.fill")
                            .foregroundStyle(BrandTheme.primary)
                    }
                } footer: {
                    if let message = reminders.statusMessage {
                        Text(message)
                    } else {
                        Text("Os lembretes funcionam localmente no seu iPhone, mesmo sem internet.")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(BrandTheme.background)
            .navigationTitle("Lembretes")
            .task {
                await reminders.refreshAuthorizationStatus()
            }
        }
    }
}
