# capacitor-plugin-nfc

Capacitor plugin to start/stop NFC tag reading and receive tag data (`cardInfo`, `balance`) via events on iOS and Android.

## Install

```bash
npm install capacitor-plugin-nfc
npx cap sync
```

## Usage

```typescript
import { NFC } from 'capacitor-plugin-nfc';

// Listen for NFC tag data
const handle = await NFC.addListener('nfcTagRead', (tagData) => {
  console.log('cardInfo:', tagData.cardInfo);
  console.log('balance:', tagData.balance);
});

// Start reading NFC tags
await NFC.startReading();

// Stop reading when you are done
await NFC.stopReading();

// Remove the listener
await handle.remove();
```

## API

### startReading()

Start reading NFC tags.

**Returns:** `Promise<{ status: 'started' }>`

---

### stopReading()

Stop reading NFC tags.

**Returns:** `Promise<{ status: 'stopped' }>`

---

### addListener('nfcTagRead', ...)

Listen for NFC tag data. This will emit tag data whenever an NFC tag is scanned.

| Param | Type |
| --- | --- |
| **`eventName`** | `'nfcTagRead'` |
| **`listenerFunc`** | `(tagData: { cardInfo: string; balance: string; }) => void` |

**Returns:** `Promise<PluginListenerHandle>`

## License

MIT
