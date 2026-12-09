const http = require('http');
const fs = require('fs');
const path = require('path');
const { WebSocketServer } = require('ws');

const rooms = new Map(); // room -> { host, viewers:Set, last }
const getRoom = (n) => {
  if (!rooms.has(n)) rooms.set(n, { host: null, viewers: new Set(), last: null });
  return rooms.get(n);
};

const server = http.createServer((req, res) => {
  const file = path.join(__dirname, 'public', 'index.html');
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(500); return res.end('error'); }
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end(data);
  });
});

const wss = new WebSocketServer({ noServer: true });

server.on('upgrade', (req, socket, head) => {
  const u = new URL(req.url, 'http://x');
  if (u.pathname !== '/ws') return socket.destroy();
  wss.handleUpgrade(req, socket, head, (ws) => {
    ws.role = u.searchParams.get('role') === 'host' ? 'host' : 'view';
    ws.room = (u.searchParams.get('room') || 'phong1').slice(0, 40);
    wss.emit('connection', ws);
  });
});

wss.on('connection', (ws) => {
  const room = getRoom(ws.room);
  ws.isAlive = true;
  ws.on('pong', () => (ws.isAlive = true));

  if (ws.role === 'host') {
    if (room.host && room.host !== ws) room.host.close();
    room.host = ws;
    room.viewers.forEach((v) => v.send(JSON.stringify({ type: 'live' })));
    ws.on('message', (data, isBinary) => {
      if (!isBinary) return;
      room.last = data;
      room.viewers.forEach((v) => v.readyState === 1 && v.send(data, { binary: true }));
    });
    ws.on('close', () => {
      if (room.host === ws) {
        room.host = null;
        room.last = null;
        room.viewers.forEach((v) => v.send(JSON.stringify({ type: 'offline' })));
      }
    });
  } else {
    room.viewers.add(ws);
    ws.send(JSON.stringify({ type: room.host ? 'live' : 'offline' }));
    if (room.last) ws.send(room.last, { binary: true });
    ws.on('close', () => room.viewers.delete(ws));
  }
});

setInterval(() => {
  wss.clients.forEach((ws) => {
    if (!ws.isAlive) return ws.terminate();
    ws.isAlive = false;
    ws.ping();
  });
}, 25000);

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => console.log('Server chạy ở cổng ' + PORT));
