package com.allthestreet.plugin.nfc;

import android.app.Activity;
import android.content.Context;
import android.nfc.NfcAdapter;
import android.nfc.Tag;
import android.nfc.tech.IsoDep;

import org.json.JSONObject;
import android.util.Log;

public class NFC {
    private NfcAdapter nfcAdapter;
    private Context context;
    private NFCListener listener;


    // Context만 받는 생성자
    public NFC(Context context) {
        this.context = context;
        this.nfcAdapter = NfcAdapter.getDefaultAdapter(context);
    }

    public void startReading(NFCListener nfclistener) {
        // 기존 리스너 제거
        if (this.listener != null) {
            this.listener = null;
        }
        this.listener = nfclistener;
        if (nfcAdapter == null || !nfcAdapter.isEnabled()) {
            notifyError("NFC 기능을 사용할 수 없습니다.");
            return;
        }
        nfcAdapter.enableReaderMode((Activity) context, tag -> {
            handleTag(tag);
        }, NfcAdapter.FLAG_READER_NFC_A | NfcAdapter.FLAG_READER_SKIP_NDEF_CHECK, null);

        notifyStatus("Called NFC started");
    }

    public void stopReading() {
        if (nfcAdapter != null) {
            nfcAdapter.disableReaderMode((Activity) context);
            this.listener = null;
            notifyStatus("Called NFC stopped");
        }
    }

    private void handleTag(Tag tag) {
        // 태그 ID를 가져와서 중복 처리 방지
        IsoDep isoDep = IsoDep.get(tag);
        if (isoDep != null) {
            try {
                Log.d("lake hook","called handleTag");

                isoDep.connect();

                // Select App 명령어 전송
                byte[] selectAppCommand = new byte[]{
                        (byte) 0x00, (byte) 0xA4, (byte) 0x04, (byte) 0x00, (byte) 0x07,
                        (byte) 0xD4, (byte) 0x10, (byte) 0x00, (byte) 0x00, (byte) 0x03,
                        (byte) 0x00, (byte) 0x01, (byte) 0x00
                };
                byte[] response = isoDep.transceive(selectAppCommand);

                // 잔액 조회 명령어 전송
                byte[] readPurseCommand = new byte[]{
                        (byte) 0x90, (byte) 0x4C, (byte) 0x00, (byte) 0x00, (byte) 0x04
                };
                byte[] balanceResponse = isoDep.transceive(readPurseCommand);

                // JSON 객체 생성 및 데이터 추가
                JSONObject result = new JSONObject();
                result.put("cardInfo", bytesToHex(response));
                result.put("balance", bytesToHex(balanceResponse).substring(0, bytesToHex(balanceResponse).length() - 4)); // 뒤에 90 00 제거
                notifyData(result);
                isoDep.close();
            } catch (Exception e) {
                notifyError("NFC 태그를 읽는 중 오류가 발생했습니다: " + e.getMessage());
            }
        } else {
            notifyError("지원하지 않는 태그입니다.");
        }
    }

    private void notifyStatus(String status) {
        if (this.listener != null) {
            this.listener.onStatus(status);
        }
    }

    private void notifyData(JSONObject data) {
        if (this.listener != null) {
            this.listener.onData(data);
        }
    }

    private void notifyError(String message) {
        if (this.listener != null) {
            this.listener.onError(message);
        }
    }

    private final char[] HEX_ARRAY = "0123456789ABCDEF".toCharArray();

    public String bytesToHex(byte[] bytes) {
        char[] hexChars = new char[bytes.length * 2];
        for (int n = 0; n < bytes.length; n++) {
            int v = bytes[n] & 0xFF; // Unsigned 처리
            hexChars[n * 2] = HEX_ARRAY[v >>> 4]; // 상위 4비트 추출
            hexChars[n * 2 + 1] = HEX_ARRAY[v & 0x0F]; // 하위 4비트 추출
        }
        return new String(hexChars);
    }

    public interface NFCListener {
        void onStatus(String status);

        void onData(JSONObject data);

        void onError(String message);
    }
}
