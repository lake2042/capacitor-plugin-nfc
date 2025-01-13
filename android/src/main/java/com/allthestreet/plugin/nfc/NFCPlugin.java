package com.allthestreet.plugin.nfc;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

import org.json.JSONObject;
import org.json.JSONException;

@CapacitorPlugin(name = "NFC")
public class NFCPlugin extends Plugin {
    private NFC implementation;

    @Override
    public void load() {
        // Plugin이 로드될 때 NFC 객체 초기화
        implementation = new NFC(getContext());
    }

    /**
     * Start reading NFC tags.
     */
    @PluginMethod()
    public void startReading(PluginCall call) {
        if (implementation != null) {           
            // 새로운 리스너 설정
            NFC.NFCListener listener = new NFC.NFCListener() {
                @Override
                public void onStatus(String status) {
                    call.resolve(new JSObject().put("status", status));
                }

                @Override
                public void onData(JSONObject data) {
                    try {
                        notifyListeners("nfcTagRead", JSObject.fromJSONObject(data));
                        // implementation.stopReading();
                    } catch (JSONException e) {
                        e.printStackTrace();
                        call.reject("NFC ocurred Error", e);
                    }
                }

                @Override
                public void onError(String message) {
                    call.reject("NFC ocurred Error", message);
                }
            };

            // 리스너를 설정하고 NFC 읽기 시작
            implementation.startReading(listener);

            call.resolve(new JSObject().put("status", "started"));
        } else {
            call.reject("NFC implementation is not initialized.");
        }
    }

    /**
     * Stop reading NFC tags.
     */
    @PluginMethod()
    public void stopReading(PluginCall call) {
        if (implementation != null) {
            implementation.stopReading();
            call.resolve(new JSObject().put("status", "stopped"));
        } else {
            call.reject("NFC implementation is not initialized.");
        }
    }
}
