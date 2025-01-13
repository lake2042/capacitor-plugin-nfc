import type { PluginListenerHandle } from '@capacitor/core';

// export interface NFCPlugin {
//   echo(options: { value: string }): Promise<{ value: string }>;
// }

export interface NFCPlugin {
  /**
   * Start reading NFC tags.
   */
  startReading(): Promise<{ status: 'started' }>;

  /**
   * Stop reading NFC tags.
   */
  stopReading(): Promise<{ status: 'stopped' }>;

  /**
   * Listen for NFC tag data.
   * This will emit tag data whenever an NFC tag is scanned.
   */
  addListener(
    eventName: 'nfcTagRead',
    listenerFunc: (tagData: { cardInfo: string, balance:string }) => void
  ): Promise<PluginListenerHandle>;
}
