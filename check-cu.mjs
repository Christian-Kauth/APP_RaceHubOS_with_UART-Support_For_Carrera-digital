// Read-only CU firmware connection check. Do not run while RaceHubOS or
// another terminal program owns the serial port.
import { resolve } from 'node:path';
import { homedir } from 'node:os';
import { pathToFileURL } from 'node:url';

const repo = resolve(process.argv[2] || resolve(homedir(), 'RaceHubOS'));
const path = process.argv[3] || '/dev/ttyUSB0';
let serial;
try {
  const { SerialService } = await import(
    pathToFileURL(resolve(repo, 'packages/backend/src/services/serial.js')).href
  );
  serial = new SerialService({ timeout: 3000 });
  console.log(`Verbindungstest: ${path}, 19200 Baud, 8N1`);
  await serial.connect(`USB:${path}`);
  console.log('OK: Gültige Firmware-Antwort von der Control Unit empfangen.');
} catch (error) {
  console.error('FEHLER:', error.message);
  process.exitCode = 1;
} finally {
  if (serial) await serial.disconnect();
}
