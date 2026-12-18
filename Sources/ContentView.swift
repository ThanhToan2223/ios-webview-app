import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var viewModel = WebViewModel()
    @AppStorage("saved_website_url") private var savedURLString: String = AppConfig.defaultURLString
    @AppStorage("show_bottom_toolbar") private var showBottomToolbar: Bool = AppConfig.showBottomToolbarByDefault
    @State private var isShowingSettings = false

    private var activeHomeURL: String {
        AppConfig.lockSingleWebsiteMode ? AppConfig.defaultURLString : savedURLString
    }

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading && viewModel.estimatedProgress < 1.0 {
                ProgressView(value: viewModel.estimatedProgress)
                    .progressViewStyle(.linear)
                    .tint(.accentColor)
                    .frame(height: 2)
            }

            ZStack {
                WebViewContainer(
                    viewModel: viewModel,
                    initialURLString: activeHomeURL
                )

                if let errorMessage = viewModel.errorMessage {
                    errorOverlay(message: errorMessage)
                }

                if !AppConfig.lockSingleWebsiteMode && !showBottomToolbar {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button {
                                isShowingSettings = true
                            } label: {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(11)
                                    .background(Color.black.opacity(0.45))
                                    .clipShape(Circle())
                            }
                            .padding(.trailing, 14)
                            .padding(.bottom, 14)
                        }
                    }
                }
            }

            if !AppConfig.lockSingleWebsiteMode && showBottomToolbar {
                Divider()
                bottomToolbar
            }
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(
                savedURLString: $savedURLString,
                showBottomToolbar: $showBottomToolbar,
                onApplyURL: { newURL in
                    viewModel.load(urlString: newURL)
                },
                onClearCache: { done in
                    viewModel.clearWebsiteData(completion: done)
                }
            )
        }
    }

    private var bottomToolbar: some View {
        HStack {
            Button {
                viewModel.goBack()
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 18, weight: .medium))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .disabled(!viewModel.canGoBack)

            Button {
                viewModel.goForward()
            } label: {
                Image(systemName: "chevron.forward")
                    .font(.system(size: 18, weight: .medium))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .disabled(!viewModel.canGoForward)

            Button {
                if viewModel.isLoading {
                    viewModel.stopLoading()
                } else {
                    viewModel.reload()
                }
            } label: {
                Image(systemName: viewModel.isLoading ? "xmark" : "arrow.clockwise")
                    .font(.system(size: 17, weight: .medium))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }

            Button {
                viewModel.load(urlString: activeHomeURL)
            } label: {
                Image(systemName: "house")
                    .font(.system(size: 17, weight: .medium))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }

            Button {
                isShowingSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 17, weight: .medium))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
        .padding(.horizontal, 8)
        .background(Color(UIColor.systemBackground))
    }

    private func errorOverlay(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 46))
                .foregroundColor(.secondary)

            Text("Không thể tải trang")
                .font(.headline)

            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            HStack(spacing: 12) {
                Button {
                    viewModel.reload()
                } label: {
                    Text("Thử lại")
                        .fontWeight(.semibold)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 10)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                if !AppConfig.lockSingleWebsiteMode {
                    Button {
                        isShowingSettings = true
                    } label: {
                        Text("Đổi URL")
                            .fontWeight(.semibold)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Color(UIColor.secondarySystemBackground))
                            .foregroundColor(.primary)
                            .cornerRadius(10)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(UIColor.systemBackground))
    }
}
