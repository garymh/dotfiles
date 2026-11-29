// karabiner-commands.js — receives Karabiner-Elements' `send_user_command` datagrams on its default
// endpoint; karabiner/rules/*.ts send `{"command": "<name>"}`. Delivery doesn't activate HS2, so
// frontmost() inside a handler is still the app the key was pressed in.
const { send: sendToOmniFocus } = require("./send-to-omnifocus.js");

const COMMANDS = {
  omnifocus: sendToOmniFocus,
};

// Karabiner's default endpoint, in a per-user 0700 directory. HS2 has no getuid(); the home
// directory's owner is the user.
const uid = hs.fs.attributes(hs.fs.homeDirectory()).ownerID;
const ENDPOINT = `/Library/Application Support/org.pqrs/tmp/user/${uid}/user_command_receiver.sock`;

function onCommand(text) {
  let name;
  try {
    name = JSON.parse(text).command;
  } catch (e) {
    console.error("[karabiner-commands] bad payload: " + text);
    return;
  }
  const handler = COMMANDS[name];
  if (!handler) {
    console.error("[karabiner-commands] unknown command: " + name);
    return;
  }
  Promise.resolve(handler()).catch((e) => console.error("[karabiner-commands] " + name + ": " + e));
}

// A receiving socket keeps itself and its callback alive; bind() replaces a stale socket file.
hs.socket
  .createUnixDatagram()
  .setCallback((event, sock, data) => {
    if (event === "data") onCommand(hs.socket.decodeText(data, true));
    else if (event === "error") console.error("[karabiner-commands] " + data);
  })
  .bind(ENDPOINT)
  .receive();
