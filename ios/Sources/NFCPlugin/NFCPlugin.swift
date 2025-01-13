import Foundation
import Capacitor

@objc(NFCPlugin)
public class NFCPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "NFCPlugin"
    public let jsName = "NFC"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "startReading", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "stopReading", returnType: CAPPluginReturnPromise)
    ]
    private let implementation = NFC()

    // NotificationCenter 리스너를 관리하는 배열
    private var nfcObservers: [NSObjectProtocol] = []

    /**
     * Start reading NFC tags.
     */
    @objc func startReading(_ call: CAPPluginCall) {
        print("startReading called")

        // 기존 리스너 제거
        for observer in nfcObservers {
            NotificationCenter.default.removeObserver(observer)
        }
        nfcObservers.removeAll()

        // 새로운 리스너 등록
        let startedObserver = NotificationCenter.default.addObserver(forName: NSNotification.Name("NFCStarted"), object: nil, queue: nil) { _ in
            call.resolve(["status": "started"])
        }

        let errorObserver = NotificationCenter.default.addObserver(forName: NSNotification.Name("NFCError"), object: nil, queue: nil) { notification in
            if let message = notification.userInfo?["message"] as? String {
                call.reject(message)
            }
        }

        let dataObserver = NotificationCenter.default.addObserver(forName: NSNotification.Name("NFCData"), object: nil, queue: nil) { notification in
            if let data = notification.userInfo?["data"] as? [String: String] {
                print("Received NFC Data: \(data)")
                self.notifyListeners("nfcTagRead", data: data)

                // 태그 스캔 완료 후 NFC 정지
                self.stopReading(nil) // call 대신 nil 전달
            } else {
                print("No records received in notification.")
            }
        }

        // 등록된 Observer 저장
        nfcObservers.append(contentsOf: [startedObserver, errorObserver, dataObserver])

        // NFC 세션 시작
        implementation.startReading()
    }

    /**
     * Stop reading NFC tags.
     */
    @objc func stopReading(_ call: CAPPluginCall?) {
        // NFC 세션 정지
        implementation.stopReading()

        // NotificationCenter 리스너 제거
        for observer in nfcObservers {
            NotificationCenter.default.removeObserver(observer)
        }
        nfcObservers.removeAll()

        // 요청된 경우, 상태를 리턴
        if let call = call {
            call.resolve(["status": "stopped"])
        }
    }
}
