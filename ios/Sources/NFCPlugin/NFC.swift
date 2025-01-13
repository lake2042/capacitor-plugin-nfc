import Foundation
import CoreNFC

@objc public class NFC: NSObject, NFCTagReaderSessionDelegate {
    var nfcSession: NFCTagReaderSession?

    // NFC 읽기 시작
    @objc public func startReading() {
        guard NFCTagReaderSession.readingAvailable else {
            NotificationCenter.default.post(name: NSNotification.Name("NFCError"), object: nil, userInfo: ["message": "NFC 기능을 사용할수 없습니다."])
            return
        }

        // 사용자 권한 요청
        if #available(iOS 14.0, *) {
            let authStatus = NFCTagReaderSession.readingAvailable
            if !authStatus {
                NotificationCenter.default.post(name: NSNotification.Name("NFCError"), object: nil, userInfo: ["message": "NFC 기능 권한이 없습니다."])
                return
            }
        }

        // NFC 세션 시작
        if nfcSession == nil {
            nfcSession = NFCTagReaderSession(pollingOption: .iso14443, delegate: self, queue: nil)
            nfcSession?.alertMessage = "カードを携帯の裏側に近づけてください。"
            nfcSession?.begin()
            NotificationCenter.default.post(name: NSNotification.Name("NFCStarted"), object: nil)
        }
    }

    // NFC 세션 종료
    @objc public func stopReading() {
        nfcSession?.invalidate()
        nfcSession = nil
    }

    // 세션이 활성화될 때 호출되는 델리게이트 메서드
    public func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {
        print("NFC session이 활성화 되었습니다.")
    }

    // 세션이 오류로 인해 무효화되었을 때 호출되는 델리게이트 메서드
    public func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
        NotificationCenter.default.post(name: NSNotification.Name("NFCError"), object: nil, userInfo: ["message": error.localizedDescription])
        nfcSession = nil
    }

    // 태그가 감지되었을 때 호출되는 델리게이트 메서드
    public func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {        
        // 첫 번째 태그 가져오기
        guard let firstTag = tags.first, case let .iso7816(iso7816Tag) = firstTag else {
            session.invalidate(errorMessage: "지원하지 않는 카드 입니다.")
            return
        }

        // 태그 연결
        session.connect(to: firstTag) { [weak self] error in
            guard let self = self else { return }
            
            if let error = error {
                session.invalidate(errorMessage: "정보 연결에 실패하였습니다.")
                return
            }

            // 로딩 중 메시지 업데이트
            self.nfcSession?.alertMessage = "データを読み取っています..."

            // selectApp 명령어 생성
            let selectAppData = Data([0x00, 0xA4, 0x04, 0x00, 0x07, 0xD4, 0x10, 0x00, 0x00, 0x03, 0x00, 0x01, 0x00]) // 티머니 00A40400+D 410 00 000 30001+00
            //let selectAppData = Data([0x00, 0xA4, 0x04, 0x00, 0x07, 0xA0, 0x00, 0x00, 0x04, 0x52, 0x00, 0x01, 0x00]) // 전국호환카드 00A40400+A0000004520001+00
            guard let selectApp = NFCISO7816APDU(data: selectAppData) else {
                session.invalidate(errorMessage: "카드 정보를 가져오는데 실패하였습니다.")
                return
            }

            // selectApp 명령어 전송
            iso7816Tag.sendCommand(apdu: selectApp) { data, sw1, sw2, error in
                if let error = error {
                    session.invalidate(errorMessage: "카드정보를 가져오는데 실패하였습니다.")
                    return
                }

                print("카드정보: \(data.hexDescription)")
                // 카드 정보 저장
                let cardInfo = data.hexDescription

                // 다음 명령어 실행 전에 메시지 업데이트
                self.nfcSession?.alertMessage = "残高を確認しています..."

                // readPurse 명령어 생성 및 전송
                self.sendReadPurseCommand(session: session, iso7816Tag: iso7816Tag, cardInfo: cardInfo)
            }
        }
    }

    private func sendReadPurseCommand(session: NFCTagReaderSession, iso7816Tag: NFCISO7816Tag, cardInfo: String) {
        // readPurse 명령어 생성
        let readPurseData = Data([0x90, 0x4C, 0x00, 0x00, 0x04]) // 티머니 잔액조회 904C000004
        //let readPurseData = Data([0x90, 0x5C, 0x00, 0x00, 0x04]) // 전국호환카드 잔액조회 905C000004
        guard let readPurse = NFCISO7816APDU(data: readPurseData) else {
            session.invalidate(errorMessage: "잔액조회에 실패하였습니다.")
            return
        }

        // readPurse 명령어 전송
        iso7816Tag.sendCommand(apdu: readPurse) { data, sw1, sw2, error in
            if let error = error {
                session.invalidate(errorMessage: "잔액정보를 가져오는데 실패하였습니다.")
                return
            }

            print("잔액: \(data.hexDescription)")

            // 카드 정보와 잔액 데이터를 포함하는 딕셔너리 생성
            let allData: [String: String] = [
                "cardInfo": cardInfo,
                "balance": data.hexDescription
            ]
            NotificationCenter.default.post(name: NSNotification.Name("NFCData"), object: nil, userInfo: ["data": allData])
            
            self.nfcSession?.alertMessage = "読み取りが完了しました。"
            
            // 모든 작업 완료 후 세션 무효화
            session.invalidate()
        }
    }
}

extension Data {
    var hexDescription: String {
        return self.map { String(format: "%02hhx", $0) }.joined()
    }
}
