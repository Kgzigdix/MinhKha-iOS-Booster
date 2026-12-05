import SwiftUI
import UIKit

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showInfo = false

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem { Label("Tổng quan", systemImage: "speedometer") }
                .tag(0)
            ToolsView()
                .tabItem { Label("Công cụ", systemImage: "wrench.and.screwdriver") }
                .tag(1)
            JailbreakView()
                .tabItem { Label("Jailbreak", systemImage: " terminal") }
                .tag(2)
            AboutView()
                .tabItem { Label("Thông tin", systemImage: "info.circle") }
                .tag(3)
        }
        .tint(.cyan)
    }
}

struct Panel<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(.cyan)
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

struct DashboardView: View {
    @State private var battery = UIDevice.current.batteryLevel
    @State private var thermal = ProcessInfo.processInfo.thermalState
    @State private var freeSpace = DeviceStats.availableDiskSpace()

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("MINHKHA").font(.system(size: 13, weight: .bold, design: .rounded)).tracking(3).foregroundStyle(.cyan)
                        Text("iOS Booster").font(.system(size: 32, weight: .heavy, design: .rounded))
                        Text("Bảng điều khiển hiệu năng iPhone").foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)

                    HStack(spacing: 12) {
                        MetricCard(title: "Pin", value: battery >= 0 ? "\(Int(battery * 100))%" : "N/A", icon: "battery.100")
                        MetricCard(title: "Dung lượng trống", value: freeSpace, icon: "internaldrive")
                    }

                    Panel(title: "Tình trạng thiết bị", icon: "thermometer.medium") {
                        HStack {
                            Text("Nhiệt trạng hệ thống")
                            Spacer()
                            Text(thermalLabel(thermal))
                                .foregroundStyle(thermalColor(thermal))
                                .fontWeight(.semibold)
                        }
                        Text("iOS chỉ cung cấp mức trạng thái nhiệt, không cho ứng dụng đọc chính xác nhiệt độ CPU/GPU.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }

                    Panel(title: "Tối ưu an toàn", icon: "checkmark.shield") {
                        BulletRow(text: "Đóng các ứng dụng không sử dụng")
                        BulletRow(text: "Để iPhone nguội nếu máy nóng")
                        BulletRow(text: "Giữ trống ít nhất 5–10% bộ nhớ")
                        BulletRow(text: "Khởi động lại máy nếu giao diện bị khựng kéo dài")
                    }

                    Button {
                        UIDevice.current.isBatteryMonitoringEnabled = true
                        battery = UIDevice.current.batteryLevel
                        thermal = ProcessInfo.processInfo.thermalState
                        freeSpace = DeviceStats.availableDiskSpace()
                    } label: {
                        Label("Làm mới thông tin", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity).padding()
                            .background(Color.cyan.opacity(0.18))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding()
            }
            .background(Color(red: 0.035, green: 0.045, blue: 0.075).ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .onAppear {
            UIDevice.current.isBatteryMonitoringEnabled = true
            battery = UIDevice.current.batteryLevel
        }
    }

    private func thermalLabel(_ state: ProcessInfo.ThermalState) -> String {
        switch state {
        case .nominal: return "Bình thường"
        case .fair: return "Hơi nóng"
        case .serious: return "Nóng"
        case .critical: return "Quá nóng"
        @unknown default: return "Không rõ"
        }
    }

    private func thermalColor(_ state: ProcessInfo.ThermalState) -> Color {
        switch state {
        case .nominal, .fair: return .green
        case .serious: return .orange
        case .critical: return .red
        @unknown default: return .secondary
        }
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon).font(.title2).foregroundStyle(.cyan)
            Text(value).font(.title2.bold()).lineLimit(1).minimumScaleFactor(0.7)
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct BulletRow: View {
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
            Text(text).font(.subheadline)
        }
    }
}

enum DeviceStats {
    static func availableDiskSpace() -> String {
        let values = try? URL(fileURLWithPath: NSHomeDirectory()).resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
        if let bytes = values?.volumeAvailableCapacityForImportantUsage {
            return ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
        }
        return "Không rõ"
    }
}

struct ToolsView: View {
    @State private var message = ""
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 14) {
                    Panel(title: "Chế độ chơi game", icon: "gamecontroller.fill") {
                        Text("Bật Focus / Không làm phiền trước khi chơi để hạn chế thông báo làm gián đoạn.")
                        Button("Mở Cài đặt") { openSettings() }
                            .buttonStyle(BoosterButtonStyle())
                    }
                    Panel(title: "Quản lý dung lượng", icon: "internaldrive") {
                        Text("Ứng dụng không thể xóa cache của game hoặc ứng dụng khác trên iOS thường.")
                        Button("Mở cài đặt dung lượng iPhone") {
                            if let url = URL(string: "App-prefs:General&path=STORAGE_MGMT") {
                                UIApplication.shared.open(url)
                            } else { openSettings() }
                        }.buttonStyle(BoosterButtonStyle())
                    }
                    Panel(title: "Mẹo giảm giật", icon: "sparkles") {
                        BulletRow(text: "Tắt Chế độ nguồn điện thấp khi cần hiệu năng cao")
                        BulletRow(text: "Giảm độ sáng nếu máy nóng")
                        BulletRow(text: "Tránh vừa sạc vừa chơi game nặng")
                        BulletRow(text: "Cập nhật game và iOS bản ổn định")
                    }
                    Text(message).font(.footnote).foregroundStyle(.secondary)
                }.padding()
            }
            .background(Color(red: 0.035, green: 0.045, blue: 0.075).ignoresSafeArea())
            .navigationTitle("Công cụ")
        }
    }
    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}

struct JailbreakView: View {
    private let commands = [
        ("Respring giao diện", "killall -9 SpringBoard"),
        ("Làm mới đăng ký ứng dụng", "uicache -a"),
        ("Khởi động lại thiết bị", "reboot")
    ]
    @State private var copied = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 14) {
                    Panel(title: "Công cụ dành cho Jailbreak", icon: "terminal.fill") {
                        Text("Các lệnh bên dưới cần chạy thủ công trong NewTerm/terminal với quyền phù hợp. Ứng dụng không tự cấp root và không tự chạy lệnh hệ thống.")
                            .font(.subheadline)
                        ForEach(commands, id: \.0) { item in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(item.0).fontWeight(.semibold)
                                HStack {
                                    Text(item.1).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                                    Spacer()
                                    Button {
                                        UIPasteboard.general.string = item.1
                                        copied = "Đã sao chép: \(item.0)"
                                    } label: {
                                        Image(systemName: "doc.on.doc")
                                    }
                                }
                                .padding(10).background(Color.black.opacity(0.35)).clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                        Text(copied).font(.caption).foregroundStyle(.green)
                    }
                    Panel(title: "Lưu ý quan trọng", icon: "exclamationmark.triangle") {
                        BulletRow(text: "Respring sẽ đóng ứng dụng đang mở và tải lại SpringBoard.")
                        BulletRow(text: "Không có lệnh ADB trên iOS.")
                        BulletRow(text: "Không dùng tweak ép xung CPU/GPU hoặc sửa thermal throttling.")
                        BulletRow(text: "Tương thích tùy jailbreak và phiên bản iOS.")
                    }
                }.padding()
            }
            .background(Color(red: 0.035, green: 0.045, blue: 0.075).ignoresSafeArea())
            .navigationTitle("Jailbreak")
        }
    }
}

struct AboutView: View {
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text("MinhKha iOS Booster").font(.title.bold())
                Text("Phiên bản mã nguồn 1.0")
                Text("Ứng dụng hỗ trợ theo dõi một số thông tin thiết bị và cung cấp thao tác an toàn. iOS giới hạn quyền điều khiển tiến trình, CPU, GPU, RAM và cache của ứng dụng khác.")
                    .foregroundStyle(.secondary)
                Text("Không cam kết tăng FPS hoặc tăng tốc phần cứng. Hiệu quả thực tế phụ thuộc thiết bị, nhiệt độ, pin, game và phiên bản iOS.")
                    .font(.footnote).foregroundStyle(.orange)
                Spacer()
            }.padding().background(Color(red: 0.035, green: 0.045, blue: 0.075).ignoresSafeArea())
            .navigationTitle("Thông tin")
        }
    }
}

struct BoosterButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.bold())
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(Color.cyan.opacity(configuration.isPressed ? 0.12 : 0.22))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
