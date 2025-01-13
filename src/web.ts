import { WebPlugin } from '@capacitor/core';
import type { PluginListenerHandle } from '@capacitor/core';

import type { NFCPlugin } from './definitions';

export class NFCWeb extends WebPlugin implements NFCPlugin {
  async startReading(): Promise<{ status: 'started' }> {
    console.warn('NFC reading is not available on the web.');
    throw this.unavailable('NFC reading is not available on the web.');
  }

  async stopReading(): Promise<{ status: 'stopped' }> {
    console.warn('NFC reading is not available on the web.');
    throw this.unavailable('NFC reading is not available on the web.');
  }

  // Modify the listener's parameter type to match the expected shape from nfcPlugin
  addListener(
    eventName: 'nfcTagRead',
    _listenerFunc: (tagData: { cardInfo: string; balance: string; }) => void
  ): Promise<PluginListenerHandle> {
    console.warn(`Event listener for '${eventName}' is not available on the web.`);
    // Returning an empty handle since listeners can't be used on the web.
    return Promise.resolve({
      remove: () => {
        console.log('NFC event listener removed');
      },
    } as PluginListenerHandle);
  }

  async echo(options: { value: string }): Promise<{ value: string }> {
    console.log('ECHO', options);
    return options;
  }
}
