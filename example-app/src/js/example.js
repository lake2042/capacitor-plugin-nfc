import { NFC } from 'capacitor-plugin-nfc';

window.testEcho = () => {
    const inputValue = document.getElementById("echoInput").value;
    NFC.echo({ value: inputValue })
}
