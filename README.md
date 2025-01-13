# capacitor-plugin-nfc

allthestreet nfc plugin

## Install

```bash
npm install capacitor-plugin-nfc
npx cap sync
```

## API

<docgen-index>

* [`startReading()`](#startreading)
* [`stopReading()`](#stopreading)
* [`addListener('nfcTagRead', ...)`](#addlistenernfctagread-)
* [Interfaces](#interfaces)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

### startReading()

```typescript
startReading() => Promise<{ status: 'started'; }>
```

Start reading NFC tags.

**Returns:** <code>Promise&lt;{ status: 'started'; }&gt;</code>

--------------------


### stopReading()

```typescript
stopReading() => Promise<{ status: 'stopped'; }>
```

Stop reading NFC tags.

**Returns:** <code>Promise&lt;{ status: 'stopped'; }&gt;</code>

--------------------


### addListener('nfcTagRead', ...)

```typescript
addListener(eventName: 'nfcTagRead', listenerFunc: (tagData: { cardInfo: string; balance: string; }) => void) => Promise<PluginListenerHandle>
```

Listen for NFC tag data.
This will emit tag data whenever an NFC tag is scanned.

| Param              | Type                                                                      |
| ------------------ | ------------------------------------------------------------------------- |
| **`eventName`**    | <code>'nfcTagRead'</code>                                                 |
| **`listenerFunc`** | <code>(tagData: { cardInfo: string; balance: string; }) =&gt; void</code> |

**Returns:** <code>Promise&lt;<a href="#pluginlistenerhandle">PluginListenerHandle</a>&gt;</code>

--------------------


### Interfaces


#### PluginListenerHandle

| Prop         | Type                                      |
| ------------ | ----------------------------------------- |
| **`remove`** | <code>() =&gt; Promise&lt;void&gt;</code> |

</docgen-api>
