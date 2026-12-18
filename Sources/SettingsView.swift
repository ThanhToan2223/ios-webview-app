import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var savedURLString: String
    @Binding var showBottomToolbar: Bool
    let onApplyURL: (String) -> Void
    let onClearCache: (@escaping () -> Void) -> Void

    @State private var draftURL: String = ""
    @State private var cacheClearedNotice = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    private var bundleId: String {
        Bundle.main.bundleIdentifier ?? "com.example.webviewapp"
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Địa chỉ trang web")) {
                    TextField("https://example.com", text: $draftURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)

                    Button {
                        let cleaned = draftURL.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !cleaned.isEmpty else { return }
                        savedURLString = cleaned
                        onApplyURL(cleaned)
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: "safari")
                            Text("Lưu và mở trang")
                        }
                    }

                    Button {
                        draftURL = AppConfig.defaultURLString
                        savedURLString = AppConfig.defaultURLString
                        onApplyURL(AppConfig.defaultURLString)
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Khôi phục URL mặc định")
                        }
                    }
                }

                Section(header: Text("Giao diện")) {
                    Toggle("Hiện thanh điều hướng dưới", isOn: $showBottomToolbar)
                }

                Section(header: Text("Dữ liệu duyệt web")) {
                    Button(role: .destructive) {
                        onClearCache {
                            cacheClearedNotice = true
                        }
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("Xóa Cache & Cookie")
                        }
                    }

                    if cacheClearedNotice {
                        Text("Đã xóa sạch cache và cookie.")
                            .font(.footnote)
                            .foregroundColor(.green)
                    }
                }

                Section(header: Text("Thông tin ứng dụng")) {
                    HStack {
                        Text("Phiên bản")
                        Spacer()
                        Text(appVersion).foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Bundle ID")
                        Spacer()
                        Text(bundleId)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Cài đặt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                draftURL = savedURLString
            }
        }
        .navigationViewStyle(.stack)
    }
}
